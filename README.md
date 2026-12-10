## Usage
### Setup
```sh
sudo apt install nodejs -y
npm install
```

### Run Redeploy Script
```sh
./redeploy_script.sh start
./redeploy_script.sh usage
```

### Serve Redeploy Script
`redeploy.js` needs Node 20.12 or newer to read `.env`. The server runs it under nvm's Node 26.

GitHub signs every webhook delivery with the webhook's secret, and `redeploy.js` rejects any request without a valid signature. In the webhook's settings on GitHub, set the content type to `application/json` and set a secret. Put the same secret in `.env`, which git ignores:
```sh
WEBHOOK_SECRET=...
```

Only pushes to `main` trigger a redeploy.

```sh
node redeploy.js
```

### Keep Redeploy Script Alive
```sh
pm2 start "node redeploy.js" --name redeploy
```

### Adding Startup Script to Reboot
#### Option 1
```sh
pm2 startup     # follow prompts
```

#### Option 2
```sh
crontab -e

...

@reboot sh $HOME/personal_website_webhooks/startup_script.sh >> $HOME/personal_website_webhooks/output.log 2>&1
```

### Back Up Website Data
`backup-website.sh` saves the data that exists only on the server, meaning the SQLite database and the gitignored wedding files, to `~/backups/website-YYYY-MM-DD.tar.gz`. It keeps the newest 14 backups. The server runs its own copy from `~/bin` every night at 07:30 UTC, so copy the script there again after changing it:
```sh
crontab -e

...

30 7 * * * $HOME/bin/backup-website.sh >> $HOME/backups/backup.log 2>&1
```
