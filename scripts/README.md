# Scripts

## n8n-watchdog.sh

The n8n workflows are built to watch the other containers. This script watches n8n itself, and runs outside it so
that it still works when n8n is down.

Every minute, from cron, it checks that the `n8n` container is running and not stuck in a crash loop. If something is
wrong, it:

1. Waits a minute and looks again, so an update or a quick restart doesn't set it off.
2. Restarts n8n, or starts it from its compose file if the container is gone.
3. Sends a Telegram message that says whether that worked. If the problem lasts or keeps coming back, you get one
   message an hour, and the log has every restart.

To install it, make a file `~/.config/n8n-watchdog.env` with your own values:

```
TELEGRAM_BOT_TOKEN=your-bot-token
TELEGRAM_CHAT_ID=your-chat-id
N8N_COMPOSE_PATH=/path/to/n8n/compose.yml
```

Make sure only you can read it, because the token controls your bot:

```bash
chmod 600 ~/.config/n8n-watchdog.env
```

Then run `crontab -e` and add this line:

```
* * * * * /path/to/n8n-watchdog.sh
```

It keeps a log in `~/n8n-watchdog.log`. If the log can't be written, the restart and the message still happen. To stop
it for a while, for example during maintenance, create the file `~/.n8n-watchdog.pause`, and delete it afterwards.

## n8n-workflows/

n8n workflows, exported as JSON. In n8n, use "Import from File" and then fill in the values that start with `YOUR_`.

| Folder | What it does |
|--------|--------------|
| [homelab-monitor](n8n-workflows/homelab-monitor/) | Four workflows built to watch the homelab, restart what is down and ask AI for a diagnosis |
