# Project: Configuration VPN WireGuard Full-Tunnel sur OPNsense
**Date:** 9 juillet 2026 | **Category:** Sécurité Réseau / Accès Distant | **MITRE Tactic:** T1133 (External Remote Services) / T1572 (Protocol Tunneling)

## 1. Objective
Déploiement et sécurisation d'un tunnel VPN WireGuard en mode Full-Tunnel sur un pare-feu OPNsense positionné dans un environnement de Double NAT (derrière un routeur ISP/Box Internet). L'objectif final est d'encapsuler et d'acheminer l'intégralité du trafic internet et local du client nomade à travers la passerelle domestique sécurisée.

## 🛠 2. Environment & Tools
* **IP Publique (ISP) :** `<IP_PUBLIQUE_ISP>` (Dynamique)
* **Routeur Border / ISP :** 192.168.1.1
* **Pare-feu (Interface WAN OPNsense) :** 192.168.1.15 (Derrière la box)
* **Sous-réseau VPN WireGuard (Tunnel) :** 10.8.0.0/24
* **IP Serveur (OPNsense) :** 10.8.0.1
* **IP Client (PC Portable Windows) :** 10.8.0.2
* **Protocole & Cryptographie :** WireGuard (UDP/51820), Curve25519, ChaCha20, Poly1305

## 3. Methodology & Execution
### Étape 1 : Traversée du Double NAT (Routeur ISP)
* Configuration d'une règle de redirection de port (Port Forwarding / PAT) sur la box ISP :
  * Port externe : 51820
  * Port interne : 51820
  * Protocole : UDP (Impératif pour WireGuard)
  * Équipement cible : 192.168.1.15 (WAN OPNsense)
  * IP sources autorisées : Toutes (`any`)

### Étape 2 : Configuration de l'Instance Serveur OPNsense
* Activation globale du service WireGuard dans l'interface d'administration.
* Création de l'instance applicative `wg0` (Nommé "Home") :
  * Port d'écoute : 51820
  * Adresse du tunnel : 10.8.0.1/24
  * Liaison de la clé publique du pair distant configuré (`PC_Portable`).

### Étape 3 : Règles de Filtrage du Pare-feu (Firewall Rules)
* **Règle WAN (Entrée) :**
  * Action : Passer (Pass)
  * Protocole : UDP
  * Source : `any`
  * Destination : Ce pare-feu (`This firewall`), Port 51820
* **Règle d'interface (WireGuard Groupe) :**
  * Action : Passer (Pass)
  * Protocole : `any`
  * Source : Réseau WireGuard (Group) net (`10.8.0.0/24`)
  * Destination : `any` (Nécessaire pour le Full-Tunnel afin de joindre l'Internet et les VLANs internes)

### Étape 4 : Traduction d'Adresse Réseau (Outbound NAT)
* Passage du mode NAT sortant d'OPNsense en mode **Hybride** (Génération de règles NAT sortantes hybrides).
* Création d'une règle manuelle persistante :
  * Interface : WAN
  * Protocole : `any`
  * Source : `WireGuard (Group) net`
  * Port Source : `any`
  * Destination : `any`
  * Traduction / Cible : Adresse de l'interface (`Interface address`)

## 4. Results & Artifacts
Fichier de configuration client WireGuard (`client.conf`) appliqué sur l'hôte distant Windows :
```ini
[Interface]
PrivateKey = <CLIENT_PRIVATE_KEY>
Address = 10.8.0.2/32
DNS = 1.1.1.1
MTU = 1360

[Peer]
PublicKey = <SERVER_PUBLIC_KEY>
Endpoint = <IP_PUBLIQUE_ISP>:51820
AllowedIPs = 0.0.0.0/0, ::/0
PersistentKeepalive = 25
