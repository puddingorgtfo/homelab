# Stirling PDF

Browser-based PDF manipulation toolkit. Merge, split, rotate, compress, convert, add
watermarks, OCR, and more — all locally, no data leaves your server.

## Ports

| Port | Purpose |
|------|---------|
| 8080 | Web UI |

## Notes

- People sign in through [Authentik](../../infrastructure/authentik/) with OpenID Connect. Create a provider for it
  there and put `AUTHENTIK_ISSUER`, `AUTHENTIK_CLIENT_ID` and `AUTHENTIK_CLIENT_SECRET` in `.env`.
- `STIRLING_INITIAL_PASSWORD` is for the first local admin account.
- New accounts are not created by themselves (`SECURITY_OAUTH2_AUTOCREATEUSER=false`). Add people first.
- OCR (making scanned PDFs text-searchable) is built in via Tesseract.
- Supports many operations that would otherwise require Acrobat Pro.
- **Official docs**: https://github.com/Stirling-Tools/Stirling-PDF
