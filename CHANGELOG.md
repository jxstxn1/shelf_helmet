## 3.0.0

Parity update with [helmet](https://github.com/helmetjs/helmet) up to `v9.0.0`:

- **Breaking:** `Content-Security-Policy`:
  - Throw an `ArgumentError` when a directive value should be quoted (e.g. `self`, `none`, `unsafe-inline`, `nonce-...`, `sha256-...`).
  - Tighten directive name validation to require valid directive names matching `^[a-z](?:[a-zA-Z0-9-]*[a-zA-Z0-9])?$`.
  - `ContentSecurityPolicyOptions.getDefaultDirectives` now returns a deep copy on each access.
  - Precompute the static CSP header value when creating the middleware instead of on every request.
- **Breaking:** `Referrer-Policy`:
  - Remove `ReferrerPolicyToken.emptyString` (empty string is no longer a valid policy).
  - Throw an `ArgumentError` when `policies` is empty or contains duplicate policy tokens.
- **Breaking:** `Strict-Transport-Security`:
  - Throw an `ArgumentError` when `maxAge` is negative or exceeds 36500 days (~100 years).
- **Added:** `Cross-Origin-Opener-Policy`:
  - Add `CrossOriginOpenerPolicyOptions.noopenerAllowPopups` (`noopener-allow-popups`).
- Update CI `pana` minimum score threshold to `160` and resolve static analysis lints.

## 2.3.0

- Set default of `strict-transport-security` to `max-age=31536000` aka 365 days. Following the recommendation of this [Issue](https://github.com/helmetjs/helmet/issues/457)

## 2.2.1

- Add `As pharaoh middleware` section in README.

## 2.2.0

- Add `CrossOriginEmbedderPolicy unsafe-none`.
- Improve `As dart_frog middleware` section in README.

## 2.1.1

- Replace `_` with `-` in pubpsec

## 2.1.0

- Add support for dart >= 3.0.0

## 2.0.0

- **Breaking**: Disabled `crossOriginEmbedderPolicy` by default.
- Added issue tracker and topics.

## 1.1.0

- Now Exporting:
  - `CrossOriginEmbedderPolicy`
  - `CrossOriginOpenerPolicy`
  - `XContentTypeOptions`

## 1.0.0

- Initial version.
