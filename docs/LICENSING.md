# Licensing and third-party materials

## Project license

The original source code and project documentation in this repository are released under the **MIT License**. The repository-root `LICENSE` file contains the full terms.

You may use, copy, modify, merge, publish, distribute, sublicense, and sell copies of the project, subject to retaining the copyright notice and MIT permission notice in copies or substantial portions of the Software. The Software is provided without warranty; see the license text for details.

## Third-party materials

- Third-party components retain their own original licenses and notices. Do not relicense upstream code under MIT unless the applicable license and permissions allow it.
- Defilade game files, Steam runtime files, art, sound, trademarks, and other proprietary assets are **not** covered by this project's MIT License.
- The MIT License does not grant permission to redistribute game files, proprietary assets, or third-party mods.

## Provenance and release checks

Before publishing source or binaries, identify the origin and license of every copied or adapted file, especially anything derived from EA.3.8 or community mods. If the license is missing or redistribution rights are unclear, exclude the material, obtain written permission, or implement an independently written replacement.

Do not publish a binary containing `Defilade.app`, `Defilade.pck`, Steam libraries, proprietary assets, or a third-party loader unless the rights holder explicitly permits redistribution.

The MIT License is a permissive open-source license, but it does not remove obligations attached to third-party materials. This document is project guidance, not legal advice.

## Historical experimental version

The supplied EA.3.8 archive's community license permits specified free noncommercial uses and redistribution, with notices and attribution, and reserves commercial use unless written permission is obtained. Those conditions are not equivalent to MIT. See the [Open Source Definition](https://opensource.org/osd), section 6. The project's independently authored public tooling and synthetic policy on main remain MIT; the EA.3.8-dependent preview is separately licensed and the loader is excluded from distribution.

Before integrating a game adapter, record file-level origins, documented permissions, and any required notices. Obtain permission applicable to MIT distribution for any adapted upstream code, or develop an independent authorized replacement. Confirm the actual game's modding permissions and use an authorized integration mechanism. Do not treat an absence of documentation as permission.

## Planned separate noncommercial Beta 7 prerelease (2026-12-20)

The maintainer chose to keep the independently authored public repository MIT and to prepare a separate, freely distributed noncommercial community-derived Beta 7 package. It is not wholly MIT-licensed. The upstream [license](https://github.com/VannilaCat/Defilade-Community-Mods/blob/main/LICENSE.txt) permits sharing modified versions for noncommercial purposes subject to its terms; retain attribution, copyright notices and modifications, and do not imply endorsement. This permission does not cover underlying game materials or establish permission for the loading mechanism.

The fresh-install RC1 candidate contains text/source only, includes the applicable upstream notices, and requires the user to independently obtain the precise EA.3.8 Mac ZIP from the [upstream release](https://github.com/VannilaCat/Defilade-Community-Mods/releases/tag/v1.0.0-EA.3.8). The installer verifies the original ZIP SHA-256 and exact loader member before local extraction; no loader or game asset is distributed. It keeps the historical private installation separate. Fresh installation and the game's permitted integration mechanism are not yet verified. This historical RC1 was not released. Do not market the noncommercial candidate as MIT, and keep the upstream-derived package separate from the MIT source-only project.

## Published noncommercial Beta 8 experimental preview (2026-12-20)

At the maintainer's direction, [v0.1.0-beta.8](https://github.com/JasonJSL302/Defilade-Trainer/releases/tag/v0.1.0-beta.8) is public as an experimental preview before the game developer's permission review is complete. No official authorization or endorsement is claimed. Use only where game/platform rules permit; unresolved permission and acceptance checks remain open. The independently authored MIT tooling on main remains separate from the noncommercial preview branch and release archive, which includes the upstream license, attribution and modification notices. The archive contains source/scripts and documentation only. It neither ships the game nor the loader; the installer obtains and verifies the pinned original upstream archive separately after user consent.