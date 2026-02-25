;; form-state-management-existential-crisis
;; Documenting the moment developers realize useState would have been sufficient
;; A blockchain record of architectural regret and complexity fatigue

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-invalid-input (err u202))
(define-constant err-unauthorized (err u203))
(define-constant err-crisis-exists (err u204))

;; Crisis severity levels
(define-constant severity-minor u1)
(define-constant severity-moderate u2)
(define-constant severity-major u3)
(define-constant severity-existential u4)

;; Data Variables
(define-data-var total-crisis-events uint u0)
(define-data-var total-libraries-abandoned uint u0)
(define-data-var total-hours-wasted uint u0)
(define-data-var highest-complexity-regret uint u0)

;; Data Maps
;; Crisis event registry
(define-map crisis-events
  { event-id: uint }
  {
    developer: principal,
    library-used: (string-ascii 30),
    form-complexity: uint,
    hours-spent-learning: uint,
    hours-spent-implementing: uint,
    realization-moment: (string-ascii 200),
    severity-level: uint,
    would-use-usestate: bool,
    regret-score: uint,
    timestamp: uint
  }
)

;; Library comparison and regret metrics
(define-map library-regret-scores
  { library-name: (string-ascii 30) }
  {
    total-crisis-count: uint,
    average-regret-score: uint,
    total-hours-wasted: uint,
    usestate-preference-rate: uint,
    abandonment-count: uint
  }
)

;; Developer crisis history
(define-map developer-crisis-count
  { developer: principal }
  {
    total-crises: uint,
    total-regret-points: uint,
    libraries-tried: uint
  }
)

;; Form complexity vs solution complexity analysis
(define-map complexity-mismatch
  { event-id: uint }
  {
    actual-form-inputs: uint,
    lines-of-library-code: uint,
    lines-of-usestate-alternative: uint,
    overkill-ratio: uint
  }
)

;; Wisdom gained from crisis
(define-map crisis-lessons
  { event-id: uint }
  {
    lesson-learned: (string-ascii 250),
    will-repeat-mistake: bool,
    recommended-approach: (string-ascii 150)
  }
)

;; Read-only functions
(define-read-only (get-crisis-event (event-id uint))
  (map-get? crisis-events { event-id: event-id })
)

(define-read-only (get-library-regret-score (library-name (string-ascii 30)))
  (map-get? library-regret-scores { library-name: library-name })
)

(define-read-only (get-developer-history (developer principal))
  (map-get? developer-crisis-count { developer: developer })
)

(define-read-only (get-complexity-analysis (event-id uint))
  (map-get? complexity-mismatch { event-id: event-id })
)

(define-read-only (get-crisis-lesson (event-id uint))
  (map-get? crisis-lessons { event-id: event-id })
)

(define-read-only (get-total-crisis-events)
  (ok (var-get total-crisis-events))
)

(define-read-only (get-total-hours-wasted)
  (ok (var-get total-hours-wasted))
)

(define-read-only (get-highest-regret-score)
  (ok (var-get highest-complexity-regret))
)

;; Calculate regret score based on time wasted vs form simplicity
(define-read-only (calculate-regret-score 
    (hours-learning uint)
    (hours-implementing uint)
    (form-complexity uint))
  (let
    (
      (total-hours (+ hours-learning hours-implementing))
      (complexity-factor (if (> form-complexity u0) form-complexity u1))
      (regret (* (/ total-hours complexity-factor) u10))
    )
    (ok regret)
  )
)

;; Public functions
;; Record a crisis event
(define-public (record-crisis
    (library-used (string-ascii 30))
    (form-complexity uint)
    (hours-learning uint)
    (hours-implementing uint)
    (realization (string-ascii 200))
    (severity uint)
    (prefer-usestate bool))
  (let
    (
      (event-id (+ (var-get total-crisis-events) u1))
      (regret (unwrap-panic (calculate-regret-score hours-learning hours-implementing form-complexity)))
      (total-hours (+ hours-learning hours-implementing))
      (dev-history (default-to 
        { total-crises: u0, total-regret-points: u0, libraries-tried: u0 }
        (get-developer-history tx-sender)))
    )
    (asserts! (and (>= severity severity-minor) (<= severity severity-existential)) err-invalid-input)
    (asserts! (> form-complexity u0) err-invalid-input)
    
    ;; Store crisis event
    (map-set crisis-events
      { event-id: event-id }
      {
        developer: tx-sender,
        library-used: library-used,
        form-complexity: form-complexity,
        hours-spent-learning: hours-learning,
        hours-spent-implementing: hours-implementing,
        realization-moment: realization,
        severity-level: severity,
        would-use-usestate: prefer-usestate,
        regret-score: regret,
        timestamp: stacks-block-height
      }
    )
    
    ;; Update developer history
    (map-set developer-crisis-count
      { developer: tx-sender }
      {
        total-crises: (+ (get total-crises dev-history) u1),
        total-regret-points: (+ (get total-regret-points dev-history) regret),
        libraries-tried: (+ (get libraries-tried dev-history) u1)
      }
    )
    
    ;; Update global statistics
    (var-set total-crisis-events event-id)
    (var-set total-hours-wasted (+ (var-get total-hours-wasted) total-hours))
    (if prefer-usestate
      (var-set total-libraries-abandoned (+ (var-get total-libraries-abandoned) u1))
      true
    )
    (if (> regret (var-get highest-complexity-regret))
      (var-set highest-complexity-regret regret)
      true
    )
    
    ;; Update library regret scores
    (update-library-regret library-used regret total-hours prefer-usestate)
    
    (ok event-id)
  )
)

;; Add complexity analysis to a crisis event
(define-public (add-complexity-analysis
    (event-id uint)
    (form-inputs uint)
    (library-code-lines uint)
    (usestate-alternative-lines uint))
  (let
    (
      (event (unwrap! (get-crisis-event event-id) err-not-found))
      (overkill (if (> usestate-alternative-lines u0)
                   (/ (* (- library-code-lines usestate-alternative-lines) u100) usestate-alternative-lines)
                   u0))
    )
    (asserts! (is-eq (get developer event) tx-sender) err-unauthorized)
    
    (map-set complexity-mismatch
      { event-id: event-id }
      {
        actual-form-inputs: form-inputs,
        lines-of-library-code: library-code-lines,
        lines-of-usestate-alternative: usestate-alternative-lines,
        overkill-ratio: overkill
      }
    )
    (ok true)
  )
)

;; Record lessons learned from crisis
(define-public (record-lesson
    (event-id uint)
    (lesson (string-ascii 250))
    (will-repeat bool)
    (recommendation (string-ascii 150)))
  (let
    (
      (event (unwrap! (get-crisis-event event-id) err-not-found))
    )
    (asserts! (is-eq (get developer event) tx-sender) err-unauthorized)
    
    (map-set crisis-lessons
      { event-id: event-id }
      {
        lesson-learned: lesson,
        will-repeat-mistake: will-repeat,
        recommended-approach: recommendation
      }
    )
    (ok true)
  )
)

;; Private functions
(define-private (update-library-regret
    (library-name (string-ascii 30))
    (regret-score uint)
    (hours-wasted uint)
    (prefer-usestate bool))
  (let
    (
      (current-stats (default-to
        { total-crisis-count: u0, average-regret-score: u0, total-hours-wasted: u0, 
          usestate-preference-rate: u0, abandonment-count: u0 }
        (get-library-regret-score library-name)))
      (new-crisis-count (+ (get total-crisis-count current-stats) u1))
      (new-avg-regret (/ (+ (* (get average-regret-score current-stats) (get total-crisis-count current-stats)) 
                            regret-score) new-crisis-count))
      (new-hours (+ (get total-hours-wasted current-stats) hours-wasted))
      (preference-increment (if prefer-usestate u1 u0))
      (new-preference-rate (/ (* (+ (* (get usestate-preference-rate current-stats) 
                                     (get total-crisis-count current-stats)) 
                                  (* preference-increment u100)) u1) new-crisis-count))
      (new-abandonment (if prefer-usestate 
                          (+ (get abandonment-count current-stats) u1)
                          (get abandonment-count current-stats)))
    )
    (map-set library-regret-scores
      { library-name: library-name }
      {
        total-crisis-count: new-crisis-count,
        average-regret-score: new-avg-regret,
        total-hours-wasted: new-hours,
        usestate-preference-rate: new-preference-rate,
        abandonment-count: new-abandonment
      }
    )
    true
  )
)

;; title: form-state-management-existential-crisis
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

