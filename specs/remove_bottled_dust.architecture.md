# Architecture Design: Remove Bottled Dust from ore_dust

## System Overview

This design covers the removal of the bottled dust feature from the ore_dust mod. The removal affects item/node registration, crafting and smelting recipes, configuration defaults, and documentation. A one-time data migration handles existing bottled dust items and placed nodes on first load after upgrade.

---

## Core Components

### C1: Registration System

**Responsibility:** Owns all node, item, crafting recipe, and furnace recipe registration for the mod.

**Owns:**
- Registration of `ore_dust:*` items and nodes (dusts, bottled dusts)
- Registration of crafting recipes
- Registration of furnace/cooking recipes

**Does NOT own:**
- Configuration settings
- Data migration
- Documentation

**Removal impact:**
- Must no longer register `ore_dust:bottled_*_dust` nodes
- Must no longer register bottled dust crafting recipes
- Must no longer register bottled dust furnace recipes
- Must continue registering direct 9-dust → ingot crafting recipes (gated by C3)

---

### C2: Data Migration

**Responsibility:** One-time conversion of existing bottled dust items and placed nodes on the first mod load after the upgrade.

**Owns:**
- Detection of bottled dust items in any inventory (player, chest, furnace, node)
- Detection of bottled dust nodes placed in the world
- Conversion: each bottled dust → 8 regular dust items of matching type
- Logging migration activity

**Does NOT own:**
- Recipe registration
- Configuration persistence
- Ongoing runtime behavior

**Lifetime:** Transient — executes once on first load after upgrade, then dormant.

---

### C3: Configuration System

**Responsibility:** Owns mod settings and their defaults.

**Owns:**
- The `ore_dust.enable_direct_dust_crafting` setting
- Default value management (changed from `false` to `true`)
- Runtime access to current setting value

**Does NOT own:**
- Recipe registration logic
- Data migration
- Documentation

---

### C4: Documentation

**Responsibility:** Owns all user-facing and developer-facing documentation.

**Owns:**
- USAGE.md content
- DEVELOPMENT.md content
- README.md content

**Does NOT own:**
- Any runtime behavior
- Configuration values
- Code structure

---

## System Boundaries

| Boundary | Inside System | Outside System |
|----------|--------------|----------------|
| Mod code | Registration, migration, config | Engine (Luanti API) |
| Player data | Inventory scanning during migration | Player actions during gameplay |
| World data | Placed node scanning during migration | Ongoing world simulation |
| Other mods | Not affected (shrinkage of mineral_dust pool accepted) | Lava Crucible, moreores |

---

## Data Flow

### Upgrade data flow (one-time)

```
World load trigger
    ↓
C2: Scan all inventories for bottled dust items
    ↓
C2: Scan all loaded/known nodes for bottled dust placed nodes
    ↓
C2: Convert each → 8 matching regular dust items
    ↓
C2: Log conversions
    ↓
(No further migration on subsequent loads)
```

### Runtime data flow (after upgrade)

```
C3: Read enable_direct_dust_crafting (default: true)
    ↓
C1: If true → register 9-dust → ingot recipes
         If false → skip registration
    ↓
Player crafting input → C1 registered recipes → output or no-op
```

---

## Control Flow

### Mod load (first load after upgrade)

1. Engine loads mod
2. C3 reads setting (default `true` if not set, user value if configured)
3. C1 registers dust nodes and direct crafting recipes (gated by C3)
4. C1 does NOT register any bottled dust nodes or recipes
5. C2 runs, scans inventories and world, converts bottled dust items
6. C2 completes (no re-execution on future loads)

### Mod load (subsequent loads)

1. Engine loads mod
2. C3 reads setting
3. C1 registers dust nodes and direct recipes (gated by C3)
4. C2 is dormant — no scanning occurs

---

## Persistence Model

| What | Persists? | Notes |
|------|-----------|-------|
| Migrated bottled dust → 8 dusts | Yes — replaces the bottled dust items permanently | One-time, irreversible |
| `ore_dust.enable_direct_dust_crafting` setting | Yes — stored in `minetest.conf` | Default changed to `true` |
| Migration completion flag | Transient — determined by absence of bottled dust items | No persistent flag needed |

---

## Integration Points

| External System | Interaction | Direction |
|----------------|------------|-----------|
| Luanti engine | C1 registers items/nodes/recipes via engine API | Mod → Engine |
| Luanti engine | C2 scans inventories via engine API | Mod → Engine |
| Luanti engine | C2 accesses `minetest.registered_items` for migration | Mod → Engine |
| Luanti engine | C3 reads `minetest.settings` | Mod → Engine |
| Lava Crucible (external) | Indirect — `mineral_dust` group pool shrinks | Passive |
| moreores (external) | Bottled dust registrations removed from conditional moreores block | Mod → (none) |

---

## Failure Modes

| Failure | Impact | Degradation |
|---------|--------|-------------|
| Migration scan encounters orphan item (unknown node) | Logged as warning, item discarded | Partial — system continues |
| Migration misses some inventories | Some bottled dust items become orphan unknown items | Partial — player may lose items |
| Config setting missing/broken | Default `true` is used (per ROC) | Full — toggle ignored |
| Engine API change in item registration | Mod fails to load | Full — requires API update |

---

## Design Constraints

### D1: Silent Migration
The migration (C2) must execute without requiring any player interaction. No confirmation dialogs, chat prompts, or manual triggers.

### D2: No Data Loss
The system must not discard bottled dust items — every bottled dust must be converted to its equivalent value in regular dusts (8 dusts per bottle).

### D3: Config Backward Compatibility
Servers with an existing `minetest.conf` setting for `ore_dust.enable_direct_dust_crafting` must have their explicit value respected. Only the implicit default changes.

### D4: Documentation Consistency
No user-facing documentation may contain orphan references to bottled dust after the removal.

---

## Tradeoffs

| Tradeoff | Choice | Rationale |
|----------|--------|-----------|
| Bottle cost vs simplicity | Simplicity preferred | Bottled dust added friction without gameplay benefit |
| Backward compat vs clean slate | Migration path chosen | Existing worlds are preserved automatically |
| Config toggle vs hard removal | Toggle kept (default changed) | Server admins who prefer no direct crafting can opt out |

---

## Open Questions

None — all design decisions resolved in the requirements specification.
