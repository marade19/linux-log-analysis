# Linux Log Commands — Support Engineer Cheatsheet

> The commands you'll actually use when investigating incidents, reading logs, and debugging on a Linux server.

---

## 📄 Viewing Logs

```bash
# View entire log file
cat /var/log/app/api.log

# View last 50 lines
tail -50 /var/log/app/api.log

# Watch live log output (real-time monitoring)
tail -f /var/log/app/api.log

# View first 20 lines
head -20 /var/log/app/api.log

# View specific line range (lines 100–150)
sed -n '100,150p' /var/log/app/api.log

# View log with line numbers
cat -n /var/log/app/api.log
```

---

## 🔍 Searching & Filtering

```bash
# Find all lines containing "ERROR"
grep "ERROR" /var/log/app/api.log

# Case-insensitive search
grep -i "error" /var/log/app/api.log

# Search and show 3 lines of context before and after each match
grep -C 3 "database timeout" /var/log/app/api.log

# Search for a specific user ID
grep "user_id=1088" /var/log/app/api.log

# Search for 500 errors only
grep "status=500" /var/log/app/api.log

# Exclude a term (show all lines without "200")
grep -v "status=200" /var/log/app/api.log

# Search multiple terms (OR)
grep -E "status=500|status=502" /var/log/app/api.log

# Count how many times a pattern appears
grep -c "ERROR" /var/log/app/api.log

# Search recursively in all log files in a directory
grep -r "database timeout" /var/log/app/
```

---

## 📊 Counting & Summarising

```bash
# Count total lines (total log entries)
wc -l /var/log/app/api.log

# Count ERROR occurrences
grep -c "ERROR" /var/log/app/api.log

# Count errors by type (extract and sort)
grep "ERROR" /var/log/app/api.log | awk '{print $5}' | sort | uniq -c | sort -rn

# Top 10 most frequent error messages
grep "ERROR" /var/log/app/api.log | sort | uniq -c | sort -rn | head -10

# Count requests per HTTP status code
grep -oP 'status=\K[0-9]+' /var/log/app/api.log | sort | uniq -c | sort -rn
```

---

## 📅 Time-Based Filtering

```bash
# Find all errors from a specific date
grep "2026-04-20" /var/log/app/api.log | grep "ERROR"

# Find errors within a time range
awk '/06:15:00/,/06:30:00/' /var/log/app/api.log

# Show entries from the last hour (if using journalctl)
journalctl --since "1 hour ago"

# Show logs between specific timestamps
journalctl --since "2026-04-20 06:00:00" --until "2026-04-20 07:00:00"
```

---

## 🛠️ Advanced Filtering with awk & cut

```bash
# Extract just the timestamp and status code from each line
awk '{print $1, $8}' /var/log/app/api.log

# Extract specific field (e.g., response_ms values)
grep -oP 'response_ms=\K[0-9]+' /var/log/app/api.log

# Find all slow responses (over 3000ms)
awk -F'response_ms=' '{if ($2+0 > 3000) print $0}' /var/log/app/api.log

# Extract unique user IDs from error lines
grep "ERROR" /var/log/app/api.log | grep -oP 'user_id=\K[0-9]+' | sort -u
```

---

## 📦 Working with Compressed Logs

```bash
# View gzipped log without extracting
zcat /var/log/app/api.log.gz

# Search inside gzipped log
zgrep "ERROR" /var/log/app/api.log.gz

# Extract a gzipped log
gunzip /var/log/app/api.log.gz
```

---

## 🔁 Real-Time Monitoring

```bash
# Watch for new 500 errors in real time
tail -f /var/log/app/api.log | grep "status=500"

# Watch with colour highlighting (requires ccze)
tail -f /var/log/app/api.log | ccze -A

# Alert when a specific error appears
tail -f /var/log/app/api.log | grep --line-buffered "database timeout" | while read line; do
  echo "ALERT: $line"
done
```

---

## 📁 Key Log File Locations

```bash
/var/log/syslog              # General system log (Ubuntu/Debian)
/var/log/messages            # General system log (RHEL/CentOS)
/var/log/auth.log            # Authentication events (login, sudo)
/var/log/nginx/access.log    # Nginx web server access log
/var/log/nginx/error.log     # Nginx error log
/var/log/app/api.log         # Application API log (custom path)
journalctl -u myservice      # Systemd service logs
```

---

## Quick Reference

| Task | Command |
|---|---|
| Watch live log | `tail -f logfile` |
| Find errors | `grep "ERROR" logfile` |
| Count errors | `grep -c "ERROR" logfile` |
| Filter by date | `grep "2026-04-20" logfile` |
| Find slow responses | `awk -F'response_ms=' '{if ($2+0>3000) print}' logfile` |
| Unique error types | `grep "ERROR" logfile \| sort \| uniq -c \| sort -rn` |
