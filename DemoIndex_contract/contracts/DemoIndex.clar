;; title: DemoIndex
;; version: 1.0.0
;; summary: On-chain index reflecting demographic shifts, aging market dynamics, and generational wealth transfers
;; description: A smart contract that tracks demographic data points, generational cohorts, and wealth transfer metrics

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-invalid-generation (err u101))
(define-constant err-invalid-value (err u102))
(define-constant err-not-found (err u103))
(define-constant err-unauthorized (err u104))

;; Generation cohort identifiers
(define-constant GENERATION-SILENT u1)
(define-constant GENERATION-BOOMER u2)
(define-constant GENERATION-X u3)
(define-constant GENERATION-MILLENNIAL u4)
(define-constant GENERATION-Z u5)
(define-constant GENERATION-ALPHA u6)

;; data vars
;;
(define-data-var index-value uint u10000) ;; Base index value (10000 = 100.00%)
(define-data-var total-wealth-tracked uint u0)
(define-data-var last-update-block uint u0)
(define-data-var authorized-updaters (list 10 principal) (list contract-owner))

;; data maps
;;

;; Track demographic metrics by generation
(define-map generation-metrics
    { generation-id: uint }
    {
        population-percentage: uint,  ;; Percentage in basis points (10000 = 100%)
        wealth-percentage: uint,      ;; Wealth share in basis points
        median-age: uint,
        wealth-transfer-rate: uint,   ;; Annual transfer rate in basis points
        last-updated: uint
    }
)

;; Track wealth transfer events
(define-map wealth-transfers
    { transfer-id: uint }
    {
        from-generation: uint,
        to-generation: uint,
        amount: uint,
        timestamp: uint,
        recorded-by: principal
    }
)

;; Track individual demographic data points
(define-map demographic-snapshots
    { snapshot-id: uint }
    {
        total-population: uint,
        median-age-overall: uint,
        dependency-ratio: uint,  ;; Ratio of dependents to working age (in basis points)
        timestamp: uint,
        block-height: uint
    }
)

;; Counters
(define-data-var transfer-counter uint u0)
(define-data-var snapshot-counter uint u0)

;; public functions
;;

;; Initialize generation metrics
(define-public (initialize-generation (generation-id uint)
                                      (pop-pct uint)
                                      (wealth-pct uint)
                                      (median-age uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (and (>= generation-id GENERATION-SILENT)
                      (<= generation-id GENERATION-ALPHA)) err-invalid-generation)
        (asserts! (and (<= pop-pct u10000) (<= wealth-pct u10000)) err-invalid-value)
        (ok (map-set generation-metrics
            { generation-id: generation-id }
            {
                population-percentage: pop-pct,
                wealth-percentage: wealth-pct,
                median-age: median-age,
                wealth-transfer-rate: u0,
                last-updated: block-height
            }
        ))
    )
)

;; Update generation metrics
(define-public (update-generation-metrics (generation-id uint)
                                         (pop-pct uint)
                                         (wealth-pct uint)
                                         (median-age uint)
                                         (transfer-rate uint))
    (begin
        (asserts! (is-authorized-updater tx-sender) err-unauthorized)
        (asserts! (and (>= generation-id GENERATION-SILENT)
                      (<= generation-id GENERATION-ALPHA)) err-invalid-generation)
        (asserts! (and (<= pop-pct u10000) (<= wealth-pct u10000)) err-invalid-value)
        (ok (map-set generation-metrics
            { generation-id: generation-id }
            {
                population-percentage: pop-pct,
                wealth-percentage: wealth-pct,
                median-age: median-age,
                wealth-transfer-rate: transfer-rate,
                last-updated: block-height
            }
        ))
    )
)

;; Record a wealth transfer event
(define-public (record-wealth-transfer (from-gen uint) (to-gen uint) (amount uint))
    (let
        (
            (transfer-id (+ (var-get transfer-counter) u1))
        )
        (asserts! (is-authorized-updater tx-sender) err-unauthorized)
        (asserts! (and (>= from-gen GENERATION-SILENT) (<= from-gen GENERATION-ALPHA)) err-invalid-generation)
        (asserts! (and (>= to-gen GENERATION-SILENT) (<= to-gen GENERATION-ALPHA)) err-invalid-generation)
        (asserts! (> amount u0) err-invalid-value)

        (map-set wealth-transfers
            { transfer-id: transfer-id }
            {
                from-generation: from-gen,
                to-generation: to-gen,
                amount: amount,
                timestamp: block-height,
                recorded-by: tx-sender
            }
        )
        (var-set transfer-counter transfer-id)
        (var-set total-wealth-tracked (+ (var-get total-wealth-tracked) amount))
        (ok transfer-id)
    )
)

;; Record a demographic snapshot
(define-public (record-demographic-snapshot (total-pop uint)
                                           (median-age uint)
                                           (dependency-ratio uint))
    (let
        (
            (snapshot-id (+ (var-get snapshot-counter) u1))
        )
        (asserts! (is-authorized-updater tx-sender) err-unauthorized)
        (asserts! (> total-pop u0) err-invalid-value)

        (map-set demographic-snapshots
            { snapshot-id: snapshot-id }
            {
                total-population: total-pop,
                median-age-overall: median-age,
                dependency-ratio: dependency-ratio,
                timestamp: block-height,
                block-height: block-height
            }
        )
        (var-set snapshot-counter snapshot-id)
        (ok snapshot-id)
    )
)

;; Update the index value based on demographic changes
(define-public (update-index-value (new-value uint))
    (begin
        (asserts! (is-authorized-updater tx-sender) err-unauthorized)
        (asserts! (> new-value u0) err-invalid-value)
        (var-set index-value new-value)
        (var-set last-update-block block-height)
        (ok new-value)
    )
)

;; Add an authorized updater
(define-public (add-authorized-updater (updater principal))
    (let
        (
            (current-list (var-get authorized-updaters))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (< (len current-list) u10) err-invalid-value)
        (var-set authorized-updaters (unwrap-panic (as-max-len? (append current-list updater) u10)))
        (ok true)
    )
)

;; read only functions
;;

;; Get current index value
(define-read-only (get-index-value)
    (ok (var-get index-value))
)

;; Get generation metrics
(define-read-only (get-generation-metrics (generation-id uint))
    (ok (map-get? generation-metrics { generation-id: generation-id }))
)

;; Get wealth transfer details
(define-read-only (get-wealth-transfer (transfer-id uint))
    (ok (map-get? wealth-transfers { transfer-id: transfer-id }))
)

;; Get demographic snapshot
(define-read-only (get-demographic-snapshot (snapshot-id uint))
    (ok (map-get? demographic-snapshots { snapshot-id: snapshot-id }))
)

;; Get total wealth tracked
(define-read-only (get-total-wealth-tracked)
    (ok (var-get total-wealth-tracked))
)

;; Get last update block
(define-read-only (get-last-update-block)
    (ok (var-get last-update-block))
)

;; Get transfer counter
(define-read-only (get-transfer-count)
    (ok (var-get transfer-counter))
)

;; Get snapshot counter
(define-read-only (get-snapshot-count)
    (ok (var-get snapshot-counter))
)

;; Calculate weighted index based on generation wealth percentages
(define-read-only (calculate-weighted-index)
    (let
        (
            (boomer-metrics (unwrap! (map-get? generation-metrics { generation-id: GENERATION-BOOMER }) (ok u0)))
            (gen-x-metrics (unwrap! (map-get? generation-metrics { generation-id: GENERATION-X }) (ok u0)))
            (millennial-metrics (unwrap! (map-get? generation-metrics { generation-id: GENERATION-MILLENNIAL }) (ok u0)))
            (gen-z-metrics (unwrap! (map-get? generation-metrics { generation-id: GENERATION-Z }) (ok u0)))

            (boomer-weight (get wealth-percentage boomer-metrics))
            (gen-x-weight (get wealth-percentage gen-x-metrics))
            (millennial-weight (get wealth-percentage millennial-metrics))
            (gen-z-weight (get wealth-percentage gen-z-metrics))

            (total-weight (+ (+ boomer-weight gen-x-weight) (+ millennial-weight gen-z-weight)))
        )
        (ok total-weight)
    )
)

;; private functions
;;

;; Check if caller is authorized updater
(define-private (is-authorized-updater (caller principal))
    (is-some (index-of (var-get authorized-updaters) caller))
)
