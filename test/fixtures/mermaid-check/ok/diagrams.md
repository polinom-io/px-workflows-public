# Synthetic diagrams

A flowchart:

```mermaid
flowchart LR
  A[Request] --> B{Valid?}
  B -->|yes| C[Store]
  B -->|no| D[Reject]
```

A sequence diagram in a tilde fence:

~~~mermaid
sequenceDiagram
  participant Client
  participant API
  Client->>API: GET /status
  API-->>Client: 200 OK
~~~

An example inside a longer fence is text, not a diagram:

````markdown
```mermaid
this is not parsed
```
````

Other code blocks are skipped:

```bash
echo "not mermaid"
```
