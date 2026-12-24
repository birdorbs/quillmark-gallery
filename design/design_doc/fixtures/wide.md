~~~
$quill: design_doc@0.1
$kind: main
title: A Durable Outbox for Rider Alerts
authors:
  - name: Maximilian Aurelius Featherstonehaugh
    role: Database Engineer
    email: maximilian.featherstonehaugh@systems.birdorbs.example
  - name: Tomás Okafor
    role: Staff Engineer
  - name: Hubert Blaine Wolfeschlegelsteinhausenbergerdorff
    email: "hubert.o'wolfeschlegelsteinhausenbergerdorff@informatics.uni.example"
organization: Birdorbs Systems
status: in_review
issued: 2026-12-07
reviewers:
  - role: Security team
    state: changes_requested
    reviewed: 2026-12-11
    note: Keep phone numbers out of the log.
  - name: Priya Raman
    role: Director of Engineering
    state: approved
    reviewed: 2026-12-10
summary: Rider alerts are sent from memory and lost when the sender restarts. We propose to write each alert to a table first and to send it from there.
goals:
  - No alert is lost when a service restarts.
~~~

The path of an alert, 85 characters wide:

```text
┌────────────┐   tx    ┌──────────────┐  claim   ┌──────────────┐  send  ┌──────────┐
│ prediction │ ──────► │ alert_outbox │ ───────► │ alert-worker │ ─────► │ provider │
└────────────┘         └──────────────┘          └──────┬───────┘        └──────────┘
                                                        │ attempt
                                                        ▼
                                                 ┌──────────────┐
                                                 │ alert_attempt│
                                                 └──────────────┘
```

The same with the rider's phone at the end, 117 wide and drawn in plain characters:

```
+--------------+        +--------------+        +--------------+        +--------------+        +-------------------+
|  prediction  | -----> | alert_outbox | -----> | alert-worker | -----> |   provider   | -----> |   rider's phone   |
+--------------+        +--------------+        +--------------+        +--------------+        +-------------------+
```

# The table

```sql
CREATE INDEX alert_outbox_due ON alert_outbox (next_attempt_at) WHERE state = 'pending';
```

- A worker claims a batch, and `G1` in code stays as typed while G1 in the text is a link:

  ```python
  def claim(connection, worker, limit=100):
      for row in connection.execute(CLAIM, {"worker": worker, "limit": limit, "now": datetime.now(timezone.utc)}):
          if row.attempts < MOST_ATTEMPTS:
              yield Alert(id=row.id, rider=row.rider, body=row.body, attempts=row.attempts + 1)
  ```

# What the log shows

```text
2026-12-04T17:02:11.482Z alert-worker level=warn msg="provider refused" alert=81723 attempt=3 status=429 retry_in=120s
curl https://alerts.systems.birdorbs.example/v1/callback?token=8f14e45fceea167a5a36dedd4bea2543c9f0f895fb98ab9159f51fd0297e236d
```

The signature sent with it is `v1_8f14e45fceea167a5a36dedd4bea2543c9f0f895fb98ab9159f51fd0297e236d`.
