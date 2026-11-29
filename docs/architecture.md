# Feldmarkt migration architecture

> Status: Blueprint. Three pictures of the move in [scenario](guides/scenario.md), locked by [ADRs](adr/README.md). Nothing here has been applied to a cloud account.

The VPC, the EKS cluster, and the Argo CD path already exist. This architecture does not build them again ([ADR-0002](adr/0002-eks-gitops-storefront.md)). It shows how `archiv` and `storefront` join them.

| Box | Owner in this blueprint |
|-----|-------------------------|
| Frankfurt colo, both virtual machines | Source. Stays on through hypercare. |
| Site-to-site VPN | Temporary path for MGN and DMS ([ADR-0005](adr/0005-site-to-site-vpn-temporary.md)). |
| MGN, EC2 cutover instance, private DNS for `archiv` | Wave 1. |
| DMS, private RDS, `storefront` image, digest pin, CI shape | Wave 2. |
| EKS, Argo CD, load balancer | Existing platform. Used, not created here. |
| Colo power-off and VPN removal | Wave 3. Described only. No code. |

## 1. Today, in the colo

Callers never touch AWS. Two Ubuntu virtual machines sit in the rented Frankfurt rack.

```mermaid
flowchart LR
 staff((Two archive users)) -->|private DNS| Archiv[archiv VM]
 shoppers((Shoppers)) -->|public DNS| Shop[storefront VM]
 Archiv --- Disk["/var/lib/feldmarkt"]
 Shop --- Jar[Spring Boot JAR port 8080]
 Shop --- Pg[(PostgreSQL)]
```

| Piece | How it runs |
|-------|-------------|
| `archiv` | systemd on port 8443. Archive data is the 40 GB disk at `/var/lib/feldmarkt`. |
| `storefront` | systemd runs one Spring Boot JAR. A shell script copies each new JAR onto the machine. |
| PostgreSQL | On the `storefront` virtual machine. Same major version that RDS will run. The JAR is the only application that writes it. |
| DNS | Private record points at `archiv`. Public record points at `storefront`. |

## 2. During the move

The colo is still production. AWS holds a copy and a rehearsal.

```mermaid
flowchart LR
 subgraph colo [Frankfurt colo still production]
 ArchivVM[archiv VM]
 ShopVM[storefront JAR and PostgreSQL]
 end

 subgraph aws [AWS eu-central-1]
 VPN[Site-to-site VPN]
 MGN[MGN]
 Test[MGN test instance]
 DMS[DMS]
 RDS[(RDS non-prod data)]
 EKS[EKS dev and stage]
 end

 staff((Archive users)) -->|private DNS still colo| ArchivVM
 shoppers((Shoppers)) -->|public DNS still colo| ShopVM
 ArchivVM --- VPN
 ShopVM --- VPN
 VPN --- MGN
 MGN --> Test
 VPN --- DMS
 DMS --> RDS
 EKS --> RDS
```

| Path | What moves across the VPN | What callers still use |
|------|---------------------------|------------------------|
| `archiv` | MGN agent replicates the machine. A test instance has already booted and served port 8443 (PRF-3). The cutover instance is not in DNS yet. | Private DNS still names the colo machine. |
| `storefront` | CI has published an image and opened digest changes. Argo CD has deployed dev and stage. Those environments read and write RDS that holds non-production data. | Public DNS still names the colo virtual machine. Production writes still go to colo PostgreSQL. |
| Database | DMS continuously replicates colo PostgreSQL into the private RDS instance that production will use. That task is running before Sunday (TGT-7). | Production writer is still the colo database. |

The archive test instance and the production RDS instance sit in private subnets. Operators reach the archive instance with Systems Manager. RDS has no public endpoint. The Spring Boot version in the image is the version on the colo machine ([ADR-0003](adr/0003-keep-spring-boot-monolith.md)).

Dev and stage must not point at the RDS instance that is receiving the production DMS copy. They use RDS with non-production data so a rehearsal cannot write the shop's production rows.

## 3. Sunday window

Writes freeze on both workloads at 02:00 CET. The pictures above stay in place until the proofs pass. This is the order inside the window ([ADR-0006](adr/0006-dns-caller-switch.md)).

```mermaid
flowchart TD
 freeze[Freeze writes on archiv and storefront]
 mgn[MGN final sync]
 dms[DMS lag reaches zero]
 disk[Checksum matches and one export succeeds]
 rows[PostgreSQL row check matches]
 seq[Sequences on RDS set from the colo]
 sync[Manual prod sync starts pods on RDS]
 health["GET /health returns 200 on those pods"]
 dnsA[Private DNS to the EC2 cutover instance]
 dnsS[Public DNS to the existing load balancer]
 stop[Stop that workload and leave its DNS on the colo]

 freeze --> mgn
 freeze --> dms
 mgn --> disk
 dms --> rows
 disk -->|pass| dnsA
 disk -->|fail| stop
 rows -->|pass| seq
 rows -->|fail| stop
 seq --> sync
 sync --> health
 health -->|pass| dnsS
 health -->|fail| stop
```

Private DNS for `archiv` waits for the disk proofs. For `storefront`, lag zero and the row check come first. Sequences are aligned, then the prod Application is synced, then `GET /health` is taken from those pods. Public DNS moves only after that 200. The database writer switches before shoppers are sent to EKS.

A snapshot of the `archiv` data volume exists before its DNS change (CUT-6).

## 4. After a clean seven days

Hypercare. Production has moved. The colo and the VPN are still there for rollback.

```mermaid
flowchart LR
 staff((Archive users)) -->|private DNS over the VPN| EC2[EC2 cutover instance]
 shoppers((Shoppers)) -->|public DNS| ALB[Existing load balancer]
 ALB -->|prod Ingress| EKS[EKS prod digest]
 EKS --> RDS[(RDS PostgreSQL writer)]

 subgraph kept [Still on for seven days]
 Colo[Colo VMs and colo PostgreSQL]
 VPN[Site-to-site VPN]
 end

 EC2 -. rollback DNS .-> Colo
 EKS -. rollback DNS and digest .-> Colo
```

| Caller | Production target | Rollback |
|--------|-------------------|----------|
| Archive users | EC2 in a private subnet, port 8443, over the VPN while it is up | 30 minutes. Private DNS back to the colo machine. Cutover instance stopped and kept. |
| Shoppers | Existing load balancer, through the prod Ingress, to the EKS pods | 15 minutes. Stop the prod pods, stop the DMS task, point DNS back at the colo VM, revert the Git digest pin. |
| Shop data | RDS is the writer | Application pointed back at colo PostgreSQL. Only rows from the write freeze are recovered. Rows written to RDS after the switch are not copied back ([ADR-0006](adr/0006-dns-caller-switch.md)). |

Wave 3, after those seven days, removes the VPN and the colo machines. The two archive users then reach port 8443 by Systems Manager port forwarding. The instance stays private. That picture has no code in this repository. The instance profile from wave 1 is what makes the forwarding possible.

## What the later code has to match

Wave 1 code is the private EC2 landing shape for the MGN cutover instance: subnet with no public address, Systems Manager, no inbound SSH from the internet, and the snapshot timing before DNS.

Wave 2 code is the `storefront` chart, the digest pin for dev, stage, and prod, the CI shape that opens a digest change and does not deploy, and the private RDS plus DMS replication shape. The production pin points at the DMS target only for the Sunday cutover. Dev and stage point at the non-production RDS data.
