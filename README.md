# BGP Router (4700router)

A simple BGP router implementation. The router takes in route updates and withdraws from fake BGP neighbors, maintains a forwarding table, forwards data packets, and responds to dump requests with an aggregated table.

## High-Level Approach

1. **Route cache**: All received route announcements are stored in a list. Withdraws remove entries by (network, netmask, peer). A separate route log records every update and withdraw for consistency.

2. **Update/withdraw propagation**:  
   - From **customer**: propagate to all other neighbors.  
   - From **peer** or **provider**: propagate only to customers.  
   Outgoing updates include only `network`, `netmask`, and `ASPath` (with our ASN prepended).

3. **Data forwarding**: For each data packet we find the best route using longest-prefix match, then tie-break by: localpref (higher), selfOrigin (true), shortest ASPath, origin (IGP > EGP > UNK), then lowest peer IP. We only forward if the relationship is legal (customer on either side); otherwise we send "no route" back to the source.

4. **Dump/table**: The current cache is aggregated (adjacent same-peer same-attribute routes merged into shorter prefixes) and returned as the table message.

5. **Aggregation**: Routes from the same peer with the same attributes (localpref, selfOrigin, ASPath, origin) are grouped; within each group, routes are sorted by network and merged in pairs when they are numerically adjacent (e.g. 192.168.0.0/24 and 192.168.1.0/24 → 192.168.0.0/23). Withdraws reduce the cache, so later dumps naturally reflect disaggregation (e.g. after withdrawing 192.168.2.0/24, 192.168.0.0/22 can break back into 192.168.0.0/23 and 192.168.3.0/24).

## Challenges

- **Aggregation order**: Adjacent networks must be merged in a deterministic way. Routes are sorted by (network base, netmask) so that only truly adjacent prefixes are merged (e.g. 192.168.0.0 and 192.168.1.0, not 192.168.0.0 and 192.168.3.0).
- **Withdraw matching**: Withdraws are applied by building a set of (network, netmask, peer) to remove and filtering the cache in one pass so all matching entries are removed.
- **No route / illegal transit**: Returning "no route" when there is no matching route or when forwarding would violate customer/peer/provider rules (e.g. peer-to-peer transit).

## Testing

- Run a single test: `./run configs/<config-file>`
- Run all configs: `make test` or loop over `configs/*.conf` with `./run`.
- The simulator prints whether the run passed and any errors (wrong table, wrong data counts, etc.).

## Files

- `4700router` – Main router program (Python 3, executable).
- `Makefile` – Ensures `4700router` is executable and provides a `test` target.
- `run` – Simulator (do not modify).
- `configs/` – Test configuration files (do not modify).
