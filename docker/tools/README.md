# Tools

Small utilities, mostly used in a browser.

## Services

| Service | Description | Port |
|---------|-------------|------|
| [Stirling PDF](stirling-pdf/) | Merge, split, convert, compress and read PDFs | 8080, inside Docker |
| [SFTPGo](sftpgo/) | File transfer over SFTP or a web page | 2022 (SFTP), 8095 (web) |
| [IT Tools](it-tools/) | 100+ small developer tools: UUIDs, base64, JWT, hashes and more | 80, inside Docker |
| [Dumbpad](dumbpad/) | Shared notepad | 3000, inside Docker |
| [Browserless](browserless/) | A Chrome browser that programs can drive, for screenshots and page checks | 3100 |

## Notes

- "Inside Docker" means the port is not published on the host. The reverse proxy reaches it over the shared network.
- Stirling PDF signs people in through [Authentik](../infrastructure/authentik/).
- Browserless runs whatever it is sent, so give it a long random `TOKEN` (`BROWSERLESS_TOKEN` in `.env`).
- n8n, the automation tool, has its own page: [docker/automation/n8n](../automation/n8n/).
