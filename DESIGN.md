# TVOY visual direction

## Product and screen job

- **Subject:** anonymous adult-to-adult letters that may become private, two-person conversations.
- **Audience:** adults who want a gentle, low-pressure way to reach someone new.
- **Primary action:** write and send one honest letter.
- **Signature:** one small firefly crossing a deep, layered forest. Ambient lights are decorative; a named firefly in the inbox is a one-to-one marker for an unopened letter.

## Design system

| Role | Token | Value |
|---|---|---|
| Night ground | `night` | `#08110C` |
| Pine surface | `pine` | `#112018` |
| Firefly glow | `gold` | `#DDE5A0` |
| Letter paper | `paper` | `#F1EBDD` |
| Quiet text | `mist` | `#CAD4C7` |

Use the firefly glow sparingly for the primary action and focal light. Keep most surfaces matte; use paper only for letter content. The firefly is a slender silhouette with translucent wings and a luminous abdomen, not a cute mascot. Serif display type is reserved for intimate, editorial moments, while body text stays legible and calm. Prefer open space and a single clear action over repeated cards, decorative metrics, or invented activity.

## Motion contract

- Ambient fireflies drift slowly on offset paths and breathe at different phases to make the night feel inhabited; they never imply users or activity.
- In the inbox preview, show exactly one named, animated firefly per unopened sample letter. The count, sender labels, and letter list must stay in sync.
- Keep the field easy to see in open space, dim it behind text, and reduce its density on small screens.
- Keep ambient motion subtle and behind content. Use finite, choreographed motion for transitions such as sending a letter.
- Respect the platform's reduced-motion setting by freezing ambient movement.
- Animate the firefly wings and light gently from the same motion source as the background; avoid independent, competing loops.

## Match and inbox preferences

- Offer `Similar age` or `Any age`, using only a broad verified adult age band rather than exposing a birth date.
- Offer `Similar gender`, `Different gender`, or `Any gender`; use inclusive grouping rather than implying gender is always binary.
- A letter may widen its sender-selected pool when the preferred pool is quiet, but only when that option is enabled. Never bypass the recipient's own inbox preferences or safety/eligibility rules.
- Base widening on eligible recipient availability, not total downloads; install counts do not guarantee that someone is online or open to a letter.
- Keep all people and messages in this prototype explicitly labeled as samples. Matching controls are previews until a real matching service exists.

## Reference boundary

Letterfly's public listing, website, and repository are reference material for atmosphere, pacing, and the relationship between light and story. The public repository is a static marketing site, not the app source. Use observations as design evidence only; TVOY must retain its own firefly mark, writing metaphor, colors, copy, layout, and illustrations. Do not inspect the supplied XAPK or reuse Letterfly code, artwork, or exact screens.
