;; DigSite Smart Contract
;; Comprehensive archaeological excavation management system
;; Version 1.0.0

;; ============================================================================
;; Error Constants
;; ============================================================================
(define-constant ERR-NOT-LEAD (err u100))
(define-constant ERR-BAD-TOOL (err u101))
(define-constant ERR-TOOL-GONE (err u102))
(define-constant ERR-SAME-TOOL (err u103))
(define-constant ERR-ID-EXISTS (err u104))
(define-constant ERR-SITE-CLOSED (err u105))
(define-constant ERR-INVALID-DEPTH (err u106))
(define-constant ERR-INVALID-SPOT (err u107))
(define-constant ERR-LOW-VALUE (err u108))

;; ============================================================================
;; Data Variables
;; ============================================================================

;; Lead archaeologist
(define-data-var lead principal tx-sender)

;; Currently active tool
(define-data-var active-tool uint u1)

;; Total tools registered
(define-data-var tool-count uint u3)

;; Site operational status
(define-data-var closed bool false)

;; Total excavations performed
(define-data-var total-digs uint u0)

;; Lead's expertise level
(define-data-var expertise-level uint u10)

;; Site preservation score
(define-data-var preservation-score uint u85)

;; Maximum dig depth allowed
(define-data-var max-depth uint u50)

;; Maximum grid location
(define-data-var max-grid uint u100)

;; Minimum artifact value threshold
(define-data-var value-threshold uint u10)

;; ============================================================================
;; Data Maps
;; ============================================================================

;; Tool definitions with properties
(define-map tools
  uint
  {
    type: (string-ascii 50),
    method: (string-ascii 200),
    ready: bool,
    got: uint,
    uses: uint,
    efficiency: uint,
    preservation: uint
  }
)

;; Excavation records
(define-map digs
  uint
  {
    tool-id: uint,
    digger: principal,
    when: uint,
    find: uint,
    depth: uint,
    spot: uint,
    quality: uint,
    condition: uint
  }
)

;; Archaeologist statistics
(define-map digger-stats
  principal
  {
    total-digs: uint,
    best-find: uint,
    avg-quality: uint,
    last-dig: uint,
    favorite-tool: uint
  }
)

;; Tool effectiveness tracking
(define-map tool-effectiveness
  uint
  (list 10 uint)
)

;; Site grid mapping
(define-map grid-data
  uint
  {
    digs-count: uint,
    total-value: uint,
    last-excavated: uint
  }
)

;; Artifact catalog
(define-map artifacts
  uint
  {
    dig-id: uint,
    category: uint,
    estimated-age: uint,
    cultural-value: uint
  }
)

;; Depth analysis
(define-map depth-stats
  uint
  {
    dig-count: uint,
    avg-value: uint,
    best-find: uint
  }
)

;; ============================================================================
;; Counters
;; ============================================================================

;; Dig counter
(define-data-var dig-count uint u0)

;; Artifact counter
(define-data-var artifact-count uint u0)

;; ============================================================================
;; Initial Setup
;; ============================================================================

;; Initialize excavation tools
(map-set tools u1 {
  type: "brush-scan",
  method: "Gentle surface clearing with minimal disturbance",
  ready: true,
  got: block-height,
  uses: u0,
  efficiency: u75,
  preservation: u95
})

(map-set tools u2 {
  type: "deep-probe", 
  method: "Core sampling extraction for subsurface analysis",
  ready: false,
  got: block-height,
  uses: u0,
  efficiency: u90,
  preservation: u70
})

(map-set tools u3 {
  type: "water-sift",
  method: "Underwater sediment filtering and artifact recovery",
  ready: false,
  got: block-height,
  uses: u0,
  efficiency: u65,
  preservation: u80
})

;; Initialize effectiveness tracking
(map-set tool-effectiveness u1 (list))
(map-set tool-effectiveness u2 (list))
(map-set tool-effectiveness u3 (list))

;; ============================================================================
;; Private Helper Functions
;; ============================================================================

;; Verify lead authorization
(define-private (is-lead (who principal))
  (is-eq who (var-get lead))
)

;; Check if site is operational
(define-private (site-open)
  (not (var-get closed))
)

;; Calculate artifact quality
(define-private (calc-quality (depth uint) (spot uint))
  (let
    (
      (depth-factor (/ (* depth u100) (var-get max-depth)))
      (spot-factor (/ (* spot u100) (var-get max-grid)))
      (balance (if (< (abs-diff depth-factor spot-factor) u30) u90 u60))
    )
    balance
  )
)

;; Calculate absolute difference
(define-private (abs-diff (a uint) (b uint))
  (if (> a b)
    (- a b)
    (- b a)
  )
)

;; Calculate artifact condition
(define-private (calc-condition (depth uint) (tool-id uint))
  (let
    (
      (tool-data (unwrap-panic (map-get? tools tool-id)))
      (preservation (get preservation tool-data))
      (depth-penalty (/ depth u2))
      (final-condition (if (> preservation depth-penalty) 
        (- preservation depth-penalty) 
        u10))
    )
    final-condition
  )
)

;; Update digger statistics
(define-private (update-digger-stats (digger principal) (find uint) (quality uint) (tool-id uint))
  (let
    (
      (current-stats (default-to 
        { total-digs: u0, best-find: u0, avg-quality: u0, last-dig: u0, favorite-tool: u1 }
        (map-get? digger-stats digger)))
      (new-total (+ (get total-digs current-stats) u1))
      (new-best (if (> find (get best-find current-stats)) find (get best-find current-stats)))
      (new-avg (/ (+ (* (get avg-quality current-stats) (get total-digs current-stats)) quality) new-total))
    )
    (map-set digger-stats digger {
      total-digs: new-total,
      best-find: new-best,
      avg-quality: new-avg,
      last-dig: block-height,
      favorite-tool: tool-id
    })
  )
)


;; Validate depth
(define-private (valid-depth? (depth uint))
  (and (> depth u0) (<= depth (var-get max-depth)))
)

;; Validate spot
(define-private (valid-spot? (spot uint))
  (and (> spot u0) (<= spot (var-get max-grid)))
)

;; ============================================================================
;; Read-Only Functions
;; ============================================================================

;; Get active tool
(define-read-only (which-active)
  (var-get active-tool)
)

;; Get tool details
(define-read-only (peek-tool (id uint))
  (map-get? tools id)
)

;; List all tools
(define-read-only (all-tools)
  (list
    (peek-tool u1)
    (peek-tool u2)
    (peek-tool u3)
  )
)

;; Get dig details
(define-read-only (peek-dig (id uint))
  (map-get? digs id)
)

;; Get lead
(define-read-only (who-leads)
  (var-get lead)
)

;; Check if closed
(define-read-only (is-closed)
  (var-get closed)
)

;; Get tool count
(define-read-only (get-tool-count)
  (var-get tool-count)
)

;; Get preservation score
(define-read-only (get-preservation)
  (var-get preservation-score)
)

;; Get expertise level
(define-read-only (get-expertise)
  (var-get expertise-level)
)

;; Get digger statistics
(define-read-only (get-digger-stats (digger principal))
  (map-get? digger-stats digger)
)

;; Get tool effectiveness
(define-read-only (get-tool-effectiveness (tool-id uint))
  (default-to (list) (map-get? tool-effectiveness tool-id))
)

;; Get grid data
(define-read-only (get-grid-data (spot uint))
  (map-get? grid-data spot)
)

;; Get artifact details
(define-read-only (get-artifact (artifact-id uint))
  (map-get? artifacts artifact-id)
)

;; Get depth statistics
(define-read-only (get-depth-stats (depth uint))
  (map-get? depth-stats depth)
)

;; Get max depth
(define-read-only (get-max-depth)
  (var-get max-depth)
)

;; Get max grid
(define-read-only (get-max-grid)
  (var-get max-grid)
)

;; Get value threshold
(define-read-only (get-threshold)
  (var-get value-threshold)
)

;; Get total artifacts
(define-read-only (total-artifacts)
  (var-get artifact-count)
)

;; ============================================================================
;; Public Functions - Lead Only
;; ============================================================================

;; Switch to different tool
(define-public (use (new-id uint))
  (let
    (
      (who tx-sender)
      (curr (var-get active-tool))
      (info (map-get? tools new-id))
    )
    (asserts! (is-lead who) ERR-NOT-LEAD)
    (asserts! (site-open) ERR-SITE-CLOSED)
    (asserts! (is-some info) ERR-TOOL-GONE)
    (asserts! (not (is-eq curr new-id)) ERR-SAME-TOOL)
    
    ;; Deactivate current tool
    (match (map-get? tools curr)
      old (map-set tools curr 
        (merge old { ready: false }))
      false
    )
    
    ;; Activate new tool and increment uses
    (match info
      fresh (map-set tools new-id
        (merge fresh { 
          ready: true,
          uses: (+ (get uses fresh) u1)
        }))
      false
    )
    
    ;; Update active tool
    (var-set active-tool new-id)
    
    (ok new-id)
  )
)

;; Add new excavation tool
(define-public (add-tool (id uint) (type (string-ascii 50)) (method (string-ascii 200)))
  (let
    (
      (who tx-sender)
    )
    (asserts! (is-lead who) ERR-NOT-LEAD)
    (asserts! (> (len type) u0) ERR-BAD-TOOL)
    (asserts! (is-none (map-get? tools id)) ERR-ID-EXISTS)
    
    (map-set tools id {
      type: type,
      method: method,
      ready: false,
      got: block-height,
      uses: u0,
      efficiency: u50,
      preservation: u50
    })
    
    ;; Increment tool count
    (var-set tool-count (+ (var-get tool-count) u1))
    
    ;; Initialize effectiveness tracking
    (map-set tool-effectiveness id (list))
    
    (ok id)
  )
)

;; Update tool efficiency
(define-public (update-efficiency (tool-id uint) (efficiency uint))
  (let
    (
      (who tx-sender)
      (tool-data (map-get? tools tool-id))
    )
    (asserts! (is-lead who) ERR-NOT-LEAD)
    (asserts! (is-some tool-data) ERR-TOOL-GONE)
    (asserts! (<= efficiency u100) ERR-INVALID-DEPTH)
    
    (match tool-data
      data (map-set tools tool-id (merge data { efficiency: efficiency }))
      false
    )
    
    (ok true)
  )
)

;; Set value threshold
(define-public (set-threshold (threshold uint))
  (let
    (
      (who tx-sender)
    )
    (asserts! (is-lead who) ERR-NOT-LEAD)
    
    (var-set value-threshold threshold)
    (ok threshold)
  )
)

;; Transfer lead role
(define-public (appoint (new-lead principal))
  (let
    (
      (who tx-sender)
    )
    (asserts! (is-lead who) ERR-NOT-LEAD)
    (var-set lead new-lead)
    (ok new-lead)
  )
)

;; Close site
(define-public (close)
  (let
    (
      (who tx-sender)
    )
    (asserts! (is-lead who) ERR-NOT-LEAD)
    (var-set closed true)
    (ok true)
  )
)

;; Reopen site
(define-public (reopen)
  (let
    (
      (who tx-sender)
    )
    (asserts! (is-lead who) ERR-NOT-LEAD)
    (var-set closed false)
    (ok true)
  )
)
