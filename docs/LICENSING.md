# Licensing and third-party materials

## Proposed model
- Original project source code: **GPL-3.0-or-later**, only after provenance and compatibility review.
- Documentation: consider **CC-BY-4.0** separately.
- Third-party components: retain their original licenses and notices; do not relicense upstream code.
- Defilade game files, Steam runtime files, art, sound, trademarks, and proprietary assets are not covered by this project's license.

## Release gate
Before publishing source, identify the origin and license of every copied/adapted file, especially anything derived from EA.3.8 or community mods. If the license is missing or redistribution rights are unclear, exclude it, obtain written permission, or implement a clean-room replacement.

Do not publish a binary containing `Defilade.app`, `Defilade.pck`, Steam libraries, proprietary assets, or a third-party loader unless the rights holder explicitly permits redistribution.

## Why GPL-3.0-or-later is proposed
A reciprocal license helps keep modifications to this project's own code available under the same terms. It does not grant rights to Defilade or third-party material.

This is a planning recommendation, not legal advice. Complete the provenance audit before the first public release.
