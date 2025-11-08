# DigSite - Archaeological Excavation Management

## Overview

DigSite is a comprehensive archaeological excavation management system built on the Stacks blockchain. It manages multiple excavation tools, tracks archaeologist performance, maintains site grid data, and catalogs artifacts with complete provenance records.

## Core Concept

The system operates using "tools" - different archaeological methodologies that apply unique formulas to depth and location inputs to calculate artifact value. Each tool has specific efficiency ratings, preservation scores, and use cases for different excavation scenarios.

## Features

### 🔨 Multiple Excavation Tools
- Three pre-configured archaeological tools
- Tool-specific efficiency and preservation metrics
- Usage tracking and effectiveness history
- Configurable tool parameters

### 👨‍🔬 Lead Management
- Designated lead archaeologist controls operations
- Expertise level tracking
- Tool switching and site management authority
- Site operational controls

### 📊 Comprehensive Tracking
- Individual archaeologist performance metrics
- Quality and condition calculations
- Grid-based spatial mapping
- Artifact cataloging system

### 🗺️ Site Grid System
- 100-location grid mapping
- Dig count per location
- Total value per grid square
- Historical excavation data

### 🏺 Artifact Catalog
- Detailed artifact records
- Category classification
- Age estimation
- Cultural value tracking

### 🛡️ Quality Control
- Depth validation (0-50 units)
- Spot validation (0-100 units)
- Value thresholds
- Condition monitoring

## Excavation Tools

### 1. Brush-Scan (ID: 1)
**Method**: Gentle surface clearing with minimal disturbance

- **Formula**: d + s (linear addition)
- **Efficiency**: 75/100
- **Preservation**: 95/100
- **Best For**: Surface surveys, delicate artifacts, minimal disturbance
- **Characteristics**: High preservation, low depth penetration, careful
- **Ideal Depth**: 0-5 units
- **Use Cases**: Initial surveys, fragile items, non-invasive archaeology

### 2. Deep-Probe (ID: 2)
**Method**: Core sampling extraction for subsurface analysis

- **Formula**: d × s² (exponential depth-location interaction)
- **Efficiency**: 90/100
- **Preservation**: 70/100
- **Best For**: Deep excavations, stratigraphic analysis, core samples
- **Characteristics**: High efficiency, moderate preservation, penetrating
- **Ideal Depth**: 10-30 units
- **Use Cases**: Deep sites, geological analysis, subsurface exploration

### 3. Water-Sift (ID: 3)
**Method**: Underwater sediment filtering and artifact recovery

- **Formula**: 2d + s/2 (depth-weighted aquatic formula)
- **Efficiency**: 65/100
- **Preservation**: 80/100
- **Best For**: Underwater sites, shipwrecks, marine archaeology
- **Characteristics**: Moderate efficiency, good preservation, specialized
- **Ideal Depth**: 5-20 units (underwater)
- **Use Cases**: Marine sites, waterlogged contexts, coastal excavations

## Smart Contract Functions

### Read-Only Functions

#### `which-active()`
Returns currently active tool ID.
```clarity
(contract-call? .dig-site which-active)
;; Returns: uint
```

#### `peek-tool(uint)`
Get detailed tool information.
```clarity
(contract-call? .dig-site peek-tool u1)
;; Returns: (optional { type, method, ready, got, uses, efficiency, preservation })
```

#### `all-tools()`
List all excavation tools.
```clarity
(contract-call? .dig-site all-tools)
;; Returns: (list of tool data)
```

#### `peek-dig(uint)`
Retrieve specific excavation details.
```clarity
(contract-call? .dig-site peek-dig u1)
;; Returns: (optional { tool-id, digger, when, find, depth, spot, quality, condition })
```

#### `total-digs()`
Get total excavations performed.
```clarity
(contract-call? .dig-site total-digs)
;; Returns: uint
```

#### `who-leads()`
Returns lead archaeologist principal.
```clarity
(contract-call? .dig-site who-leads)
;; Returns: principal
```

#### `is-closed()`
Check site operational status.
```clarity
(contract-call? .dig-site is-closed)
;; Returns: bool
```

#### `get-tool-count()`
Total tools registered.
```clarity
(contract-call? .dig-site get-tool-count)
;; Returns: uint
```

#### `get-preservation()`
Get site preservation score.
```clarity
(contract-call? .dig-site get-preservation)
;; Returns: uint (0-100)
```

#### `get-expertise()`
Get lead's expertise level.
```clarity
(contract-call? .dig-site get-expertise)
;; Returns: uint
```

#### `get-digger-stats(principal)`
View archaeologist statistics.
```clarity
(contract-call? .dig-site get-digger-stats 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
;; Returns: (optional { total-digs, best-find, avg-quality, last-dig, favorite-tool })
```

#### `get-tool-effectiveness(uint)`
Get effectiveness history for tool.
```clarity
(contract-call? .dig-site get-tool-effectiveness u1)
;; Returns: (list of effectiveness scores)
```

#### `get-grid-data(uint)`
Get excavation data for grid location.
```clarity
(contract-call? .dig-site get-grid-data u25)
;; Returns: (optional { digs-count, total-value, last-excavated })
```

#### `get-artifact(uint)`
Get artifact catalog entry.
```clarity
(contract-call? .dig-site get-artifact u1)
;; Returns: (optional { dig-id, category, estimated-age, cultural-value })
```

#### `get-depth-stats(uint)`
Get statistics for specific depth.
```clarity
(contract-call? .dig-site get-depth-stats u10)
;; Returns: (optional { dig-count, avg-value, best-find })
```

#### `get-max-depth()`
Maximum allowed depth.
```clarity
(contract-call? .dig-site get-max-depth)
;; Returns: uint
```

#### `get-max-grid()`
Maximum grid location.
```clarity
(contract-call? .dig-site get-max-grid)
;; Returns: uint
```

#### `get-threshold()`
Get minimum value threshold.
```clarity
(contract-call? .dig-site get-threshold)
;; Returns: uint
```

#### `total-artifacts()`
Total cataloged artifacts.
```clarity
(contract-call? .dig-site total-artifacts)
;; Returns: uint
```

### State-Changing Functions (Lead Only)

#### `use(uint)`
Switch to different excavation tool.
```clarity
(contract-call? .dig-site use u2)
;; Returns: (ok uint) or error
;; Errors: ERR-NOT-LEAD, ERR-SITE-CLOSED, ERR-TOOL-GONE, ERR-SAME-TOOL
```

#### `add-tool(uint, string-ascii, string-ascii)`
Register new excavation tool.
```clarity
(contract-call? .dig-site add-tool u4 "ground-radar" "Non-invasive GPR subsurface imaging")
;; Returns: (ok uint) or error
;; Errors: ERR-NOT-LEAD, ERR-BAD-TOOL, ERR-ID-EXISTS
```

#### `update-efficiency(uint, uint)`
Update tool efficiency rating.
```clarity
(contract-call? .dig-site update-efficiency u1 u85)
;; Returns: (ok bool) or error
;; Errors: ERR-NOT-LEAD, ERR-TOOL-GONE, ERR-INVALID-DEPTH
```

#### `set-threshold(uint)`
Set minimum artifact value threshold.
```clarity
(contract-call? .dig-site set-threshold u15)
;; Returns: (ok uint) or error
;; Errors: ERR-NOT-LEAD
```

#### `appoint(principal)`
Transfer lead archaeologist role.
```clarity
(contract-call? .dig-site appoint 'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG)
;; Returns: (ok principal) or error
;; Errors: ERR-NOT-LEAD
```

#### `close()`
Close excavation site.
```clarity
(contract-call? .dig-site close)
;; Returns: (ok bool) or error
;; Errors: ERR-NOT-LEAD
```

#### `reopen()`
Reopen excavation site.
```clarity
(contract-call? .dig-site reopen)
;; Returns: (ok bool) or error
;; Errors: ERR-NOT-LEAD
```

### State-Changing Functions (Anyone)

#### `dig(uint, uint)`
Perform excavation at depth and grid location.
```clarity
(contract-call? .dig-site dig u10 u25)
;; Returns: (ok uint) - artifact value found
;; Errors: ERR-SITE-CLOSED, ERR-INVALID-DEPTH, ERR-INVALID-SPOT, ERR-LOW-VALUE
```

#### `catalog(uint, uint, uint)`
Catalog discovered artifact with category and age.
```clarity
(contract-call? .dig-site catalog u1 u3 u2000)
;; Returns: (ok uint) - artifact catalog ID
;; Errors: ERR-BAD-TOOL
```

## Usage Examples

### Basic Excavation
```clarity
;; Check active tool
(contract-call? .dig-site which-active)
;; Returns: u1 (brush-scan)

;; Dig at depth 5, grid location 25
(contract-call? .dig-site dig u5 u25)
;; Returns: (ok u30) - brush-scan uses addition (5 + 25)

;; View excavation details
(contract-call? .dig-site peek-dig u1)
```

### Switching Tools for Deep Excavation
```clarity
;; Lead switches to deep-probe for subsurface work
(contract-call? .dig-site use u2)

;; Now excavations use exponential formula
(contract-call? .dig-site dig u10 u8)
;; Returns: (ok u640) - deep-probe uses 10 × 8²
```

### Grid-Based Exploration
```clarity
;; Excavate multiple spots in same grid
(contract-call? .dig-site dig u5 u25)
(contract-call? .dig-site dig u7 u25)
(contract-call? .dig-site dig u10 u25)

;; Check grid statistics
(contract-call? .dig-site get-grid-data u25)
;; Returns: { digs-count: u3, total-value: u..., last-excavated: u... }
```

### Artifact Cataloging
```clarity
;; Perform excavation
(contract-call? .dig-site dig u15 u40)

;; Catalog the find
;; dig-id: 1, category: 3 (pottery), age: 2000 years
(contract-call? .dig-site catalog u1 u3 u2000)

;; View artifact record
(contract-call? .dig-site get-artifact u1)
```

## Archaeological Guidelines

### Depth Ranges
| Depth | Era | Typical Finds |
|-------|-----|---------------|
| 0-5 | Modern | Recent artifacts |
| 5-10 | Historical | Post-medieval |
| 10-20 | Medieval | Medieval period |
| 20-35 | Ancient | Roman/Greek |
| 35-50 | Prehistoric | Stone age tools |

### Artifact Categories
| ID | Category | Examples |
|----|----------|----------|
| 1 | Stone Tools | Axes, arrowheads |
| 2 | Metalwork | Coins, weapons |
| 3 | Pottery | Vessels, shards |
| 4 | Organic | Bone, wood |
| 5 | Architecture | Building remains |

### Grid System
The site uses a 100-location grid system:
- Locations 1-25: North quadrant
- Locations 26-50: East quadrant
- Locations 51-75: South quadrant
- Locations 76-100: West quadrant

## Quality & Condition

### Quality Calculation
Quality is based on depth-location balance. Excavations with harmonious depth-spot ratios score higher (up to 90), while imbalanced ones score lower (60).

### Condition Calculation
Condition = Tool Preservation - (Depth / 2)

Higher preservation tools and shallower depths preserve artifacts better.

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | ERR-NOT-LEAD | Not authorized as lead |
| u101 | ERR-BAD-TOOL | Invalid tool specification |
| u102 | ERR-TOOL-GONE | Tool doesn't exist |
| u103 | ERR-SAME-TOOL | Already using tool |
| u104 | ERR-ID-EXISTS | Tool ID registered |
| u105 | ERR-SITE-CLOSED | Site is closed |
| u106 | ERR-INVALID-DEPTH | Invalid depth value |
| u107 | ERR-INVALID-SPOT | Invalid grid location |
| u108 | ERR-LOW-VALUE | Below value threshold |

## Data Structures

### Tool
```clarity
{
  type: (string-ascii 50),           ;; Tool name
  method: (string-ascii 200),        ;; Description
  ready: bool,                       ;; Currently active?
  got: uint,                         ;; Registration block
  uses: uint,                        ;; Times used
  efficiency: uint,                  ;; Efficiency rating
  preservation: uint                 ;; Preservation score
}
```

### Excavation
```clarity
{
  tool-id: uint,                     ;; Tool used
  digger: principal,                 ;; Archaeologist
  when: uint,                        ;; Block height
  find: uint,                        ;; Artifact value
  depth: uint,                       ;; Excavation depth
  spot: uint,                        ;; Grid location
  quality: uint,                     ;; Quality score
  condition: uint                    ;; Artifact condition
}
```

### Artifact
```clarity
{
  dig-id: uint,                      ;; Source excavation
  category: uint,                    ;; Artifact type
  estimated-age: uint,               ;; Years old
  cultural-value: uint               ;; Cultural significance
}
```

## Integration Guide

```javascript
// Connect to contract
const contract = 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM.dig-site';

// Perform excavation
const result = await callPublic('dig', [10, 25]);

// Catalog artifact
await callPublic('catalog', [1, 3, 2000]);

// View stats
const stats = await callReadOnly('get-digger-stats', [userAddress]);

// Check grid
const grid = await callReadOnly('get-grid-data', [25]);
```

## Real-World Applications

- **Academic Research**: University excavation projects
- **Cultural Heritage**: National heritage site management
- **Museum Collections**: Provenance tracking for acquisitions
- **NFT Artifacts**: Tokenize archaeological discoveries
- **DAO Governance**: Community-managed excavation sites
- **Education**: Teaching archaeological methods
- **Conservation**: Site preservation tracking

## Best Practices

1. **Start Surface**: Begin with brush-scan for initial survey
2. **Map Grid**: Systematically excavate adjacent grid locations
3. **Document Thoroughly**: Catalog all significant finds
4. **Monitor Condition**: Track artifact preservation
5. **Respect Thresholds**: Don't excavate below minimum values
6. **Use Appropriate Tools**: Match tool to depth and context

## Roadmap

- [ ] 3D site mapping
- [ ] Photogrammetry integration
- [ ] Carbon dating oracles
- [ ] Multi-layer stratigraphic analysis
- [ ] Artifact NFT minting
- [ ] Cross-site comparative database
- [ ] VR site visualization
