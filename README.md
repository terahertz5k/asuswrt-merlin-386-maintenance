# Asuswrt-Merlin 386 Maintenance

An unofficial fork of Asuswrt-Merlin for older ASUS routers on the 386 firmware line. The first build targets the **RT-AC86U** and starts from [upstream Merlin `386.14_2`](https://github.com/Asuswrt-Merlin/asuswrt-merlin.ng/commit/6a5df61aab6f3fa2dffc518994d42e4f2a27fb2b).

**Disclaimer.** This unofficial firmware is provided as is, without warranties or guarantees. Install and use it at your own risk.

### Post-quantum OpenVPN

This fork **enables post-quantum key exchange for OpenVPN**. OpenVPN 2.7.10 and OpenSSL 3.5.10 let the router negotiate hybrid `X25519MLKEM768` with compatible clients and servers.

- **Automatic** uses a mutually supported group and can fall back to classical key exchange for older peers.
- **Require hybrid key exchange** makes the server require TLS 1.3 and `X25519MLKEM768`. In `386.15`, exported profiles keep `tls-version-min 1.3` and let the client offer its default groups. This works around Android OpenVPN Connect 3.7.3 rejecting an explicit `tls-groups X25519MLKEM768` directive.

Existing RSA and ECDSA certificates continue to authenticate peers. The `386.15` server UI can generate an ML-DSA-65 CA and certificates for an instance without configured credentials. Check the OpenVPN connection log for `key agreement: X25519MLKEM768` to verify the negotiated group. [OpenVPN migration guidance](https://blog.openvpn.net/ai-threat-to-encryption-post-quantum)

### Device coverage

| Model | Build status |
|---|---|
| **RT-AC86U** | `386.15` image built and verified in ARM emulation. The earlier `386.15` build connected from Android OpenVPN Connect 3.7.3 with a profile manually edited to match this release's export. |
| **RT-AC2900** | Upstream Merlin documents use of the RT-AC86U image for this model. This fork's image is hardware-unverified on it. |
| **GT-AC2900** | Shares the Broadcom SDK and has a separate build profile. A model-specific build and validation are pending. |

### Source and builds

The first planned GitHub prerelease is `386.15` for the RT-AC86U. Its release notes cover all changes since upstream `386.14_2`. The firmware includes proprietary vendor components. See `README.proprietary` and the upstream license notices for details.

### Build for RT-AC86U

With Docker running, check out the `ac86u-386.15` tag and run these commands from the repository root.

```sh
./build.sh check
MERLIN_FIRMWARE_SERIES=386.15 MERLIN_FIRMWARE_REVISION=0 ./build.sh build
```

The build uses the pinned builder image in `Dockerfile` with container networking disabled. On a fresh Docker installation, pull the `FROM` image first so the offline build can use it. The standard firmware file is written to `release/src-rt-5.02hnd/targets/94908HND/RT-AC86U_386.15_0_ubi.w`.

The [upstream Merlin README](README-merlin.txt) documents the base firmware and its licensing.
