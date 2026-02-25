;; validation-schema-overkill-coefficient
;; A smart contract for measuring and tracking validation schema complexity
;; This contract evaluates the overkill coefficient when using Zod/Yup for simple forms

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-invalid-input (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-unauthorized (err u104))

;; Maximum values for validation
(define-constant max-complexity-score u10000)
(define-constant max-field-count u100)
(define-constant max-rule-count u500)

;; Data Variables
(define-data-var total-schemas-evaluated uint u0)
(define-data-var global-average-complexity uint u0)
(define-data-var highest-overkill-score uint u0)
(define-data-var total-fields-validated uint u0)

;; Data Maps
;; Schema registry with complexity metrics
(define-map validation-schemas
  { schema-id: uint }
  {
    creator: principal,
    library-type: (string-ascii 20),
    field-count: uint,
    rule-count: uint,
    complexity-score: uint,
    overkill-coefficient: uint,
    timestamp: uint,
    is-active: bool
  }
)

;; Field validation rules tracking
(define-map field-rules
  { schema-id: uint, field-name: (string-ascii 50) }
  {
    rule-type: (string-ascii 30),
    complexity-points: uint,
    is-necessary: bool,
    alternative-suggestion: (string-ascii 100)
  }
)

;; Library comparison metrics
(define-map library-statistics
  { library-name: (string-ascii 20) }
  {
    total-uses: uint,
    average-complexity: uint,
    average-overkill: uint,
    field-count-sum: uint
  }
)

;; User schema history
(define-map user-schemas
  { user: principal, schema-index: uint }
  { schema-id: uint }
)

(define-map user-schema-count
  { user: principal }
  { count: uint }
)

;; Read-only functions
(define-read-only (get-schema (schema-id uint))
  (map-get? validation-schemas { schema-id: schema-id })
)

(define-read-only (get-field-rule (schema-id uint) (field-name (string-ascii 50)))
  (map-get? field-rules { schema-id: schema-id, field-name: field-name })
)

(define-read-only (get-library-stats (library-name (string-ascii 20)))
  (map-get? library-statistics { library-name: library-name })
)

(define-read-only (get-total-schemas)
  (ok (var-get total-schemas-evaluated))
)

(define-read-only (get-global-average-complexity)
  (ok (var-get global-average-complexity))
)

(define-read-only (get-highest-overkill-score)
  (ok (var-get highest-overkill-score))
)

(define-read-only (get-user-schema-count (user principal))
  (default-to { count: u0 } (map-get? user-schema-count { user: user }))
)

(define-read-only (get-user-schema-id (user principal) (schema-index uint))
  (map-get? user-schemas { user: user, schema-index: schema-index })
)

;; Calculate overkill coefficient based on complexity vs necessity
(define-read-only (calculate-overkill (field-count uint) (rule-count uint) (complexity-score uint))
  (let
    (
      (baseline-necessity (+ (* field-count u10) u20))
      (actual-complexity complexity-score)
      (coefficient (if (> actual-complexity baseline-necessity)
                      (/ (* (- actual-complexity baseline-necessity) u100) baseline-necessity)
                      u0))
    )
    (ok coefficient)
  )
)

;; Public functions
;; Register a new validation schema
(define-public (register-schema 
    (library-type (string-ascii 20))
    (field-count uint)
    (rule-count uint)
    (complexity-score uint))
  (let
    (
      (schema-id (+ (var-get total-schemas-evaluated) u1))
      (overkill (unwrap-panic (calculate-overkill field-count rule-count complexity-score)))
      (current-count (get count (get-user-schema-count tx-sender)))
    )
    (asserts! (<= field-count max-field-count) err-invalid-input)
    (asserts! (<= rule-count max-rule-count) err-invalid-input)
    (asserts! (<= complexity-score max-complexity-score) err-invalid-input)
    
    ;; Store schema
    (map-set validation-schemas
      { schema-id: schema-id }
      {
        creator: tx-sender,
        library-type: library-type,
        field-count: field-count,
        rule-count: rule-count,
        complexity-score: complexity-score,
        overkill-coefficient: overkill,
        timestamp: stacks-block-height,
        is-active: true
      }
    )
    
    ;; Update user schema tracking
    (map-set user-schemas
      { user: tx-sender, schema-index: current-count }
      { schema-id: schema-id }
    )
    (map-set user-schema-count
      { user: tx-sender }
      { count: (+ current-count u1) }
    )
    
    ;; Update global statistics
    (var-set total-schemas-evaluated schema-id)
    (var-set total-fields-validated (+ (var-get total-fields-validated) field-count))
    (if (> overkill (var-get highest-overkill-score))
      (var-set highest-overkill-score overkill)
      true
    )
    
    ;; Update library statistics
    (update-library-stats library-type complexity-score overkill field-count)
    
    (ok schema-id)
  )
)

;; Add field rule to a schema
(define-public (add-field-rule
    (schema-id uint)
    (field-name (string-ascii 50))
    (rule-type (string-ascii 30))
    (complexity-points uint)
    (is-necessary bool)
    (alternative (string-ascii 100)))
  (let
    (
      (schema (unwrap! (get-schema schema-id) err-not-found))
    )
    (asserts! (is-eq (get creator schema) tx-sender) err-unauthorized)
    (asserts! (get is-active schema) err-invalid-input)
    
    (map-set field-rules
      { schema-id: schema-id, field-name: field-name }
      {
        rule-type: rule-type,
        complexity-points: complexity-points,
        is-necessary: is-necessary,
        alternative-suggestion: alternative
      }
    )
    (ok true)
  )
)

;; Deactivate a schema
(define-public (deactivate-schema (schema-id uint))
  (let
    (
      (schema (unwrap! (get-schema schema-id) err-not-found))
    )
    (asserts! (is-eq (get creator schema) tx-sender) err-unauthorized)
    
    (map-set validation-schemas
      { schema-id: schema-id }
      (merge schema { is-active: false })
    )
    (ok true)
  )
)

;; Private functions
(define-private (update-library-stats
    (library-name (string-ascii 20))
    (complexity uint)
    (overkill uint)
    (field-count uint))
  (let
    (
      (current-stats (default-to 
        { total-uses: u0, average-complexity: u0, average-overkill: u0, field-count-sum: u0 }
        (get-library-stats library-name)))
      (new-uses (+ (get total-uses current-stats) u1))
      (new-complexity-avg (/ (+ (* (get average-complexity current-stats) (get total-uses current-stats)) complexity) new-uses))
      (new-overkill-avg (/ (+ (* (get average-overkill current-stats) (get total-uses current-stats)) overkill) new-uses))
      (new-field-sum (+ (get field-count-sum current-stats) field-count))
    )
    (map-set library-statistics
      { library-name: library-name }
      {
        total-uses: new-uses,
        average-complexity: new-complexity-avg,
        average-overkill: new-overkill-avg,
        field-count-sum: new-field-sum
      }
    )
    true
  )
)

;; title: validation-schema-overkill-coefficient
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

