;; Vibrational Anomaly Detector
;; A smart contract for detecting disruptions in spiritual energy patterns and aura integrity
;; This contract monitors vibrational frequencies and identifies anomalous energy signatures

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_NOT_FOUND (err u101))
(define-constant ERR_INVALID_FREQUENCY (err u102))
(define-constant ERR_INVALID_AMPLITUDE (err u103))
(define-constant ERR_ANOMALY_EXISTS (err u104))
(define-constant ERR_INSUFFICIENT_DATA (err u105))

;; Minimum viable frequency range (Hz equivalent)
(define-constant MIN_FREQUENCY u1)
(define-constant MAX_FREQUENCY u10000)
(define-constant MIN_AMPLITUDE u1)
(define-constant MAX_AMPLITUDE u1000)
(define-constant ANOMALY_THRESHOLD u500)
(define-constant MIN_READINGS_FOR_ANALYSIS u5)

;; Data maps and variables
(define-map user-energy-profiles
  { user: principal }
  {
    baseline-frequency: uint,
    baseline-amplitude: uint,
    total-readings: uint,
    last-reading-time: uint,
    energy-stability-score: uint,
    anomaly-count: uint
  }
)

(define-map energy-readings
  { user: principal, reading-id: uint }
  {
    frequency: uint,
    amplitude: uint,
    timestamp: uint,
    energy-pattern: (string-ascii 50),
    stability-index: uint,
    is-anomalous: bool
  }
)

(define-map detected-anomalies
  { user: principal, anomaly-id: uint }
  {
    anomaly-type: (string-ascii 30),
    severity: uint,
    frequency-deviation: uint,
    amplitude-deviation: uint,
    timestamp: uint,
    description: (string-ascii 100),
    resolved: bool
  }
)

(define-map anomaly-patterns
  { pattern-id: uint }
  {
    pattern-name: (string-ascii 40),
    frequency-range-min: uint,
    frequency-range-max: uint,
    amplitude-threshold: uint,
    danger-level: uint,
    healing-recommendation: (string-ascii 150)
  }
)

(define-data-var next-reading-id uint u1)
(define-data-var next-anomaly-id uint u1)
(define-data-var next-pattern-id uint u1)
(define-data-var total-users uint u0)
(define-data-var system-active bool true)

;; Private Functions
(define-private (is-frequency-valid (frequency uint))
  (and (>= frequency MIN_FREQUENCY) (<= frequency MAX_FREQUENCY))
)

(define-private (is-amplitude-valid (amplitude uint))
  (and (>= amplitude MIN_AMPLITUDE) (<= amplitude MAX_AMPLITUDE))
)

(define-private (calculate-deviation (baseline uint) (current uint))
  (if (> current baseline)
    (- current baseline)
    (- baseline current)
  )
)

(define-private (calculate-stability-index (frequency uint) (amplitude uint) (baseline-freq uint) (baseline-amp uint))
  (let ((freq-deviation (calculate-deviation baseline-freq frequency))
        (amp-deviation (calculate-deviation baseline-amp amplitude)))
    (if (and (< freq-deviation u100) (< amp-deviation u50))
      u1000  ;; High stability
      (if (and (< freq-deviation u300) (< amp-deviation u150))
        u600   ;; Medium stability
        u200   ;; Low stability
      )
    )
  )
)

(define-private (determine-anomaly-type (freq-deviation uint) (amp-deviation uint))
  (if (> freq-deviation u800)
    "frequency-spike"
    (if (> amp-deviation u400)
      "amplitude-surge"
      (if (and (> freq-deviation u300) (> amp-deviation u200))
        "harmonic-disruption"
        "minor-fluctuation"
      )
    )
  )
)

(define-private (calculate-anomaly-severity (freq-deviation uint) (amp-deviation uint))
  (let ((combined-deviation (+ freq-deviation amp-deviation)))
    (if (> combined-deviation u1000)
      u5  ;; Critical
      (if (> combined-deviation u600)
        u4  ;; High
        (if (> combined-deviation u400)
          u3  ;; Medium
          (if (> combined-deviation u200)
            u2  ;; Low
            u1  ;; Minimal
          )
        )
      )
    )
  )
)

;; Public Functions
(define-public (initialize-user-profile (baseline-frequency uint) (baseline-amplitude uint))
  (begin
    (asserts! (is-frequency-valid baseline-frequency) ERR_INVALID_FREQUENCY)
    (asserts! (is-amplitude-valid baseline-amplitude) ERR_INVALID_AMPLITUDE)
    (asserts! (is-none (map-get? user-energy-profiles {user: tx-sender})) ERR_ANOMALY_EXISTS)
    
    (map-set user-energy-profiles
      {user: tx-sender}
      {
        baseline-frequency: baseline-frequency,
        baseline-amplitude: baseline-amplitude,
        total-readings: u0,
        last-reading-time: stacks-block-height,
        energy-stability-score: u1000,
        anomaly-count: u0
      }
    )
    
    (var-set total-users (+ (var-get total-users) u1))
    (ok true)
  )
)

(define-public (record-energy-reading (frequency uint) (amplitude uint) (energy-pattern (string-ascii 50)))
  (let ((user-profile (unwrap! (map-get? user-energy-profiles {user: tx-sender}) ERR_NOT_FOUND))
        (reading-id (var-get next-reading-id))
        (baseline-freq (get baseline-frequency user-profile))
        (baseline-amp (get baseline-amplitude user-profile))
        (freq-deviation (calculate-deviation baseline-freq frequency))
        (amp-deviation (calculate-deviation baseline-amp amplitude))
        (stability-index (calculate-stability-index frequency amplitude baseline-freq baseline-amp))
        (is-anomalous (or (> freq-deviation ANOMALY_THRESHOLD) (> amp-deviation ANOMALY_THRESHOLD))))
    
    (asserts! (var-get system-active) ERR_UNAUTHORIZED)
    (asserts! (is-frequency-valid frequency) ERR_INVALID_FREQUENCY)
    (asserts! (is-amplitude-valid amplitude) ERR_INVALID_AMPLITUDE)
    
    ;; Record the energy reading
    (map-set energy-readings
      {user: tx-sender, reading-id: reading-id}
      {
        frequency: frequency,
        amplitude: amplitude,
        timestamp: stacks-block-height,
        energy-pattern: energy-pattern,
        stability-index: stability-index,
        is-anomalous: is-anomalous
      }
    )
    
    ;; Update user profile
    (map-set user-energy-profiles
      {user: tx-sender}
      (merge user-profile
        {
          total-readings: (+ (get total-readings user-profile) u1),
          last-reading-time: stacks-block-height,
          energy-stability-score: stability-index,
          anomaly-count: (if is-anomalous 
                           (+ (get anomaly-count user-profile) u1)
                           (get anomaly-count user-profile))
        }
      )
    )
    
    ;; If anomaly detected, record it
    (if is-anomalous
      (begin
        (unwrap-panic (detect-and-record-anomaly freq-deviation amp-deviation))
        true
      )
      true
    )
    
    (var-set next-reading-id (+ reading-id u1))
    (ok reading-id)
  )
)

(define-public (detect-and-record-anomaly (freq-deviation uint) (amp-deviation uint))
  (let ((anomaly-id (var-get next-anomaly-id))
        (anomaly-type (determine-anomaly-type freq-deviation amp-deviation))
        (severity (calculate-anomaly-severity freq-deviation amp-deviation)))
    
    (map-set detected-anomalies
      {user: tx-sender, anomaly-id: anomaly-id}
      {
        anomaly-type: anomaly-type,
        severity: severity,
        frequency-deviation: freq-deviation,
        amplitude-deviation: amp-deviation,
        timestamp: stacks-block-height,
        description: "Detected significant deviation from baseline energy signature",
        resolved: false
      }
    )
    
    (var-set next-anomaly-id (+ anomaly-id u1))
    (ok anomaly-id)
  )
)

(define-public (mark-anomaly-resolved (anomaly-id uint))
  (let ((anomaly (unwrap! (map-get? detected-anomalies {user: tx-sender, anomaly-id: anomaly-id}) ERR_NOT_FOUND)))
    (map-set detected-anomalies
      {user: tx-sender, anomaly-id: anomaly-id}
      (merge anomaly {resolved: true})
    )
    (ok true)
  )
)

(define-public (add-anomaly-pattern (pattern-name (string-ascii 40)) (freq-min uint) (freq-max uint) (amp-threshold uint) (danger-level uint) (healing-rec (string-ascii 150)))
  (let ((pattern-id (var-get next-pattern-id)))
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    
    (map-set anomaly-patterns
      {pattern-id: pattern-id}
      {
        pattern-name: pattern-name,
        frequency-range-min: freq-min,
        frequency-range-max: freq-max,
        amplitude-threshold: amp-threshold,
        danger-level: danger-level,
        healing-recommendation: healing-rec
      }
    )
    
    (var-set next-pattern-id (+ pattern-id u1))
    (ok pattern-id)
  )
)

;; Read-only functions
(define-read-only (get-user-profile (user principal))
  (ok (map-get? user-energy-profiles {user: user}))
)

(define-read-only (get-energy-reading (user principal) (reading-id uint))
  (ok (map-get? energy-readings {user: user, reading-id: reading-id}))
)

(define-read-only (get-anomaly (user principal) (anomaly-id uint))
  (ok (map-get? detected-anomalies {user: user, anomaly-id: anomaly-id}))
)

(define-read-only (get-anomaly-pattern (pattern-id uint))
  (ok (map-get? anomaly-patterns {pattern-id: pattern-id}))
)

(define-read-only (get-system-stats)
  (ok {
    total-users: (var-get total-users),
    next-reading-id: (var-get next-reading-id),
    next-anomaly-id: (var-get next-anomaly-id),
    system-active: (var-get system-active)
  })
)

(define-read-only (analyze-user-stability (user principal))
  (let ((profile (unwrap! (map-get? user-energy-profiles {user: user}) ERR_NOT_FOUND)))
    (ok {
      stability-score: (get energy-stability-score profile),
      anomaly-ratio: (if (> (get total-readings profile) u0)
                       (/ (* (get anomaly-count profile) u100) (get total-readings profile))
                       u0),
      total-readings: (get total-readings profile),
      total-anomalies: (get anomaly-count profile)
    })
  )
)

