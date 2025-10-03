;; Chakra Alignment Optimizer
;; A smart contract for chakra balancing and energy flow optimization
;; This contract analyzes chakra energy levels and provides personalized alignment recommendations

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u200))
(define-constant ERR_NOT_FOUND (err u201))
(define-constant ERR_INVALID_ENERGY_LEVEL (err u202))
(define-constant ERR_CHAKRA_ALREADY_EXISTS (err u203))
(define-constant ERR_INVALID_CHAKRA_ID (err u204))
(define-constant ERR_INSUFFICIENT_READINGS (err u205))
(define-constant ERR_OPTIMIZATION_FAILED (err u206))

;; Chakra system constants
(define-constant CHAKRA_COUNT u7)
(define-constant MIN_ENERGY_LEVEL u0)
(define-constant MAX_ENERGY_LEVEL u1000)
(define-constant OPTIMAL_ENERGY_LEVEL u500)
(define-constant BALANCE_THRESHOLD u100)
(define-constant MIN_OPTIMIZATION_SESSIONS u3)

;; Chakra IDs (0-6 for the 7 main chakras)
(define-constant ROOT_CHAKRA u0)
(define-constant SACRAL_CHAKRA u1)
(define-constant SOLAR_PLEXUS_CHAKRA u2)
(define-constant HEART_CHAKRA u3)
(define-constant THROAT_CHAKRA u4)
(define-constant THIRD_EYE_CHAKRA u5)
(define-constant CROWN_CHAKRA u6)

;; Data maps and variables
(define-map chakra-profiles
  { user: principal }
  {
    root-energy: uint,
    sacral-energy: uint,
    solar-plexus-energy: uint,
    heart-energy: uint,
    throat-energy: uint,
    third-eye-energy: uint,
    crown-energy: uint,
    overall-balance: uint,
    last-assessment: uint,
    total-assessments: uint,
    optimization-sessions: uint
  }
)

(define-map chakra-readings
  { user: principal, reading-id: uint }
  {
    chakra-energies: (list 7 uint),
    balance-score: uint,
    dominant-chakra: uint,
    weakest-chakra: uint,
    timestamp: uint,
    energy-flow-direction: (string-ascii 20),
    harmony-index: uint
  }
)

(define-map alignment-recommendations
  { user: principal, recommendation-id: uint }
  {
    target-chakra: uint,
    recommendation-type: (string-ascii 30),
    priority-level: uint,
    healing-technique: (string-ascii 100),
    expected-duration: uint,
    color-therapy: (string-ascii 20),
    sound-frequency: uint,
    crystal-recommendation: (string-ascii 50)
  }
)

(define-map chakra-healing-sessions
  { user: principal, session-id: uint }
  {
    session-type: (string-ascii 40),
    target-chakras: (list 7 bool),
    duration-minutes: uint,
    effectiveness-score: uint,
    before-balance: uint,
    after-balance: uint,
    timestamp: uint,
    practitioner-notes: (string-ascii 150)
  }
)

(define-map chakra-patterns
  { pattern-id: uint }
  {
    pattern-name: (string-ascii 40),
    energy-signature: (list 7 uint),
    balance-type: (string-ascii 30),
    common-issues: (string-ascii 100),
    recommended-healing: (string-ascii 150),
    meditation-technique: (string-ascii 100)
  }
)

(define-data-var next-reading-id uint u1)
(define-data-var next-recommendation-id uint u1)
(define-data-var next-session-id uint u1)
(define-data-var next-pattern-id uint u1)
(define-data-var total-profiles uint u0)
(define-data-var system-active bool true)

;; Private Functions
(define-private (is-energy-level-valid (energy uint))
  (and (>= energy MIN_ENERGY_LEVEL) (<= energy MAX_ENERGY_LEVEL))
)

(define-private (is-chakra-id-valid (chakra-id uint))
  (< chakra-id CHAKRA_COUNT)
)

(define-private (calculate-balance-score (energies (list 7 uint)))
  (let ((total-energy (+ (+ (+ (+ (+ (+ (unwrap-panic (element-at energies u0)) 
                                       (unwrap-panic (element-at energies u1)))
                                     (unwrap-panic (element-at energies u2)))
                                   (unwrap-panic (element-at energies u3)))
                                 (unwrap-panic (element-at energies u4)))
                               (unwrap-panic (element-at energies u5)))
                             (unwrap-panic (element-at energies u6))))
        (avg-energy (/ total-energy CHAKRA_COUNT))
        (dev0 (abs-diff (unwrap-panic (element-at energies u0)) avg-energy))
        (dev1 (abs-diff (unwrap-panic (element-at energies u1)) avg-energy))
        (dev2 (abs-diff (unwrap-panic (element-at energies u2)) avg-energy))
        (dev3 (abs-diff (unwrap-panic (element-at energies u3)) avg-energy))
        (dev4 (abs-diff (unwrap-panic (element-at energies u4)) avg-energy))
        (dev5 (abs-diff (unwrap-panic (element-at energies u5)) avg-energy))
        (dev6 (abs-diff (unwrap-panic (element-at energies u6)) avg-energy))
        (total-deviation (+ (+ (+ (+ (+ (+ dev0 dev1) dev2) dev3) dev4) dev5) dev6)))
    (if (> total-deviation u0)
      (let ((penalty (/ (* total-deviation u10) CHAKRA_COUNT)))
        (if (> penalty u1000)
          u0
          (- u1000 penalty)
        )
      )
      u1000
    )
  )
)

(define-private (abs-diff (a uint) (b uint))
  (if (> a b) (- a b) (- b a))
)

(define-private (max-2 (a uint) (b uint))
  (if (> a b) a b)
)

(define-private (min-2 (a uint) (b uint))
  (if (< a b) a b)
)

(define-private (find-dominant-chakra (energies (list 7 uint)))
  (let ((e0 (unwrap-panic (element-at energies u0)))
        (e1 (unwrap-panic (element-at energies u1)))
        (e2 (unwrap-panic (element-at energies u2)))
        (e3 (unwrap-panic (element-at energies u3)))
        (e4 (unwrap-panic (element-at energies u4)))
        (e5 (unwrap-panic (element-at energies u5)))
        (e6 (unwrap-panic (element-at energies u6)))
        (max-energy (max-2 (max-2 (max-2 (max-2 (max-2 (max-2 e0 e1) e2) e3) e4) e5) e6)))
    (if (is-eq (unwrap-panic (element-at energies u0)) max-energy) u0
      (if (is-eq (unwrap-panic (element-at energies u1)) max-energy) u1
        (if (is-eq (unwrap-panic (element-at energies u2)) max-energy) u2
          (if (is-eq (unwrap-panic (element-at energies u3)) max-energy) u3
            (if (is-eq (unwrap-panic (element-at energies u4)) max-energy) u4
              (if (is-eq (unwrap-panic (element-at energies u5)) max-energy) u5
                u6
              )
            )
          )
        )
      )
    )
  )
)

(define-private (find-weakest-chakra (energies (list 7 uint)))
  (let ((e0 (unwrap-panic (element-at energies u0)))
        (e1 (unwrap-panic (element-at energies u1)))
        (e2 (unwrap-panic (element-at energies u2)))
        (e3 (unwrap-panic (element-at energies u3)))
        (e4 (unwrap-panic (element-at energies u4)))
        (e5 (unwrap-panic (element-at energies u5)))
        (e6 (unwrap-panic (element-at energies u6)))
        (min-energy (min-2 (min-2 (min-2 (min-2 (min-2 (min-2 e0 e1) e2) e3) e4) e5) e6)))
    (if (is-eq (unwrap-panic (element-at energies u0)) min-energy) u0
      (if (is-eq (unwrap-panic (element-at energies u1)) min-energy) u1
        (if (is-eq (unwrap-panic (element-at energies u2)) min-energy) u2
          (if (is-eq (unwrap-panic (element-at energies u3)) min-energy) u3
            (if (is-eq (unwrap-panic (element-at energies u4)) min-energy) u4
              (if (is-eq (unwrap-panic (element-at energies u5)) min-energy) u5
                u6
              )
            )
          )
        )
      )
    )
  )
)

(define-private (calculate-harmony-index (balance-score uint) (energy-variance uint))
  (let ((balance-factor (/ balance-score u10))
        (variance-calc (/ energy-variance u20))
        (variance-penalty (min-2 u50 variance-calc)))
    (if (> variance-penalty balance-factor)
      u0
      (- balance-factor variance-penalty)
    )
  )
)

(define-private (determine-energy-flow (energies (list 7 uint)))
  (let ((lower-chakras (+ (+ (unwrap-panic (element-at energies u0)) 
                            (unwrap-panic (element-at energies u1)))
                            (unwrap-panic (element-at energies u2))))
        (upper-chakras (+ (+ (unwrap-panic (element-at energies u4)) 
                            (unwrap-panic (element-at energies u5)))
                            (unwrap-panic (element-at energies u6)))))
    (if (> lower-chakras upper-chakras)
      "grounding"
      (if (> upper-chakras lower-chakras)
        "ascending"
        "balanced"
      )
    )
  )
)

(define-private (get-chakra-color (chakra-id uint))
  (if (is-eq chakra-id ROOT_CHAKRA) "red"
    (if (is-eq chakra-id SACRAL_CHAKRA) "orange"
      (if (is-eq chakra-id SOLAR_PLEXUS_CHAKRA) "yellow"
        (if (is-eq chakra-id HEART_CHAKRA) "green"
          (if (is-eq chakra-id THROAT_CHAKRA) "blue"
            (if (is-eq chakra-id THIRD_EYE_CHAKRA) "indigo"
              "violet"
            )
          )
        )
      )
    )
  )
)

(define-private (get-chakra-frequency (chakra-id uint))
  (if (is-eq chakra-id ROOT_CHAKRA) u396
    (if (is-eq chakra-id SACRAL_CHAKRA) u417
      (if (is-eq chakra-id SOLAR_PLEXUS_CHAKRA) u528
        (if (is-eq chakra-id HEART_CHAKRA) u639
          (if (is-eq chakra-id THROAT_CHAKRA) u741
            (if (is-eq chakra-id THIRD_EYE_CHAKRA) u852
              u963
            )
          )
        )
      )
    )
  )
)

;; Public Functions
(define-public (initialize-chakra-profile (energies (list 7 uint)))
  (begin
    (asserts! (is-eq (len energies) CHAKRA_COUNT) ERR_INVALID_ENERGY_LEVEL)
    (asserts! (is-none (map-get? chakra-profiles {user: tx-sender})) ERR_CHAKRA_ALREADY_EXISTS)
    (asserts! (and (and (and (and (and (and (is-energy-level-valid (unwrap-panic (element-at energies u0)))
                                        (is-energy-level-valid (unwrap-panic (element-at energies u1))))
                                      (is-energy-level-valid (unwrap-panic (element-at energies u2))))
                                    (is-energy-level-valid (unwrap-panic (element-at energies u3))))
                                  (is-energy-level-valid (unwrap-panic (element-at energies u4))))
                                (is-energy-level-valid (unwrap-panic (element-at energies u5))))
                              (is-energy-level-valid (unwrap-panic (element-at energies u6)))) ERR_INVALID_ENERGY_LEVEL)
    
    (let ((balance-score (calculate-balance-score energies)))
      (map-set chakra-profiles
        {user: tx-sender}
        {
          root-energy: (unwrap-panic (element-at energies u0)),
          sacral-energy: (unwrap-panic (element-at energies u1)),
          solar-plexus-energy: (unwrap-panic (element-at energies u2)),
          heart-energy: (unwrap-panic (element-at energies u3)),
          throat-energy: (unwrap-panic (element-at energies u4)),
          third-eye-energy: (unwrap-panic (element-at energies u5)),
          crown-energy: (unwrap-panic (element-at energies u6)),
          overall-balance: balance-score,
          last-assessment: stacks-block-height,
          total-assessments: u1,
          optimization-sessions: u0
        }
      )
      
      (var-set total-profiles (+ (var-get total-profiles) u1))
      (ok true)
    )
  )
)


(define-public (record-chakra-assessment (energies (list 7 uint)))
  (let ((profile (unwrap! (map-get? chakra-profiles {user: tx-sender}) ERR_NOT_FOUND))
        (reading-id (var-get next-reading-id))
        (balance-score (calculate-balance-score energies))
        (dominant-chakra (find-dominant-chakra energies))
        (weakest-chakra (find-weakest-chakra energies))
        (energy-flow (determine-energy-flow energies))
        (harmony-index (calculate-harmony-index balance-score u100)))
    
    (asserts! (var-get system-active) ERR_UNAUTHORIZED)
    (asserts! (is-eq (len energies) CHAKRA_COUNT) ERR_INVALID_ENERGY_LEVEL)
    (asserts! (and (and (and (and (and (and (is-energy-level-valid (unwrap-panic (element-at energies u0)))
                                        (is-energy-level-valid (unwrap-panic (element-at energies u1))))
                                      (is-energy-level-valid (unwrap-panic (element-at energies u2))))
                                    (is-energy-level-valid (unwrap-panic (element-at energies u3))))
                                  (is-energy-level-valid (unwrap-panic (element-at energies u4))))
                                (is-energy-level-valid (unwrap-panic (element-at energies u5))))
                              (is-energy-level-valid (unwrap-panic (element-at energies u6)))) ERR_INVALID_ENERGY_LEVEL)
    
    ;; Record the chakra reading
    (map-set chakra-readings
      {user: tx-sender, reading-id: reading-id}
      {
        chakra-energies: energies,
        balance-score: balance-score,
        dominant-chakra: dominant-chakra,
        weakest-chakra: weakest-chakra,
        timestamp: stacks-block-height,
        energy-flow-direction: energy-flow,
        harmony-index: harmony-index
      }
    )
    
    ;; Update profile with current energies
    (map-set chakra-profiles
      {user: tx-sender}
      (merge profile
        {
          root-energy: (unwrap-panic (element-at energies u0)),
          sacral-energy: (unwrap-panic (element-at energies u1)),
          solar-plexus-energy: (unwrap-panic (element-at energies u2)),
          heart-energy: (unwrap-panic (element-at energies u3)),
          throat-energy: (unwrap-panic (element-at energies u4)),
          third-eye-energy: (unwrap-panic (element-at energies u5)),
          crown-energy: (unwrap-panic (element-at energies u6)),
          overall-balance: balance-score,
          last-assessment: stacks-block-height,
          total-assessments: (+ (get total-assessments profile) u1)
        }
      )
    )
    
    ;; Generate recommendations if balance is poor
    (if (< balance-score u600)
      (begin
        (unwrap-panic (generate-alignment-recommendations weakest-chakra dominant-chakra balance-score))
        true
      )
      true
    )
    
    (var-set next-reading-id (+ reading-id u1))
    (ok reading-id)
  )
)

(define-public (generate-alignment-recommendations (weakest uint) (dominant uint) (balance uint))
  (let ((rec-id (var-get next-recommendation-id))
        (priority (if (< balance u300) u5 (if (< balance u500) u3 u1)))
        (technique (get-healing-technique weakest))
        (color (get-chakra-color weakest))
        (frequency (get-chakra-frequency weakest))
        (crystal (get-crystal-recommendation weakest)))
    
    (map-set alignment-recommendations
      {user: tx-sender, recommendation-id: rec-id}
      {
        target-chakra: weakest,
        recommendation-type: "energy-balancing",
        priority-level: priority,
        healing-technique: technique,
        expected-duration: (if (< balance u300) u60 u30),
        color-therapy: color,
        sound-frequency: frequency,
        crystal-recommendation: crystal
      }
    )
    
    (var-set next-recommendation-id (+ rec-id u1))
    (ok rec-id)
  )
)

(define-private (get-healing-technique (chakra-id uint))
  (if (is-eq chakra-id ROOT_CHAKRA) "Grounding meditation with earth connection"
    (if (is-eq chakra-id SACRAL_CHAKRA) "Creative expression and emotional release"
      (if (is-eq chakra-id SOLAR_PLEXUS_CHAKRA) "Core strength exercises and confidence building"
        (if (is-eq chakra-id HEART_CHAKRA) "Heart opening yoga and compassion practice"
          (if (is-eq chakra-id THROAT_CHAKRA) "Chanting and authentic expression"
            (if (is-eq chakra-id THIRD_EYE_CHAKRA) "Intuitive meditation and visualization"
              "Crown chakra meditation and spiritual connection"
            )
          )
        )
      )
    )
  )
)

(define-private (get-crystal-recommendation (chakra-id uint))
  (if (is-eq chakra-id ROOT_CHAKRA) "Red Jasper, Black Tourmaline, Hematite"
    (if (is-eq chakra-id SACRAL_CHAKRA) "Carnelian, Orange Calcite, Moonstone"
      (if (is-eq chakra-id SOLAR_PLEXUS_CHAKRA) "Citrine, Tiger's Eye, Yellow Jasper"
        (if (is-eq chakra-id HEART_CHAKRA) "Rose Quartz, Green Aventurine, Malachite"
          (if (is-eq chakra-id THROAT_CHAKRA) "Blue Lace Agate, Sodalite, Turquoise"
            (if (is-eq chakra-id THIRD_EYE_CHAKRA) "Amethyst, Lapis Lazuli, Clear Quartz"
              "Clear Quartz, Selenite, Crown Amethyst"
            )
          )
        )
      )
    )
  )
)

(define-public (record-healing-session (session-type (string-ascii 40)) (target-chakras (list 7 bool)) (duration uint) (effectiveness uint) (before-balance uint) (after-balance uint) (notes (string-ascii 150)))
  (let ((profile (unwrap! (map-get? chakra-profiles {user: tx-sender}) ERR_NOT_FOUND))
        (session-id (var-get next-session-id)))
    
    (asserts! (var-get system-active) ERR_UNAUTHORIZED)
    (asserts! (is-eq (len target-chakras) CHAKRA_COUNT) ERR_INVALID_CHAKRA_ID)
    (asserts! (and (is-energy-level-valid before-balance) (is-energy-level-valid after-balance)) ERR_INVALID_ENERGY_LEVEL)
    (asserts! (<= effectiveness u100) ERR_INVALID_ENERGY_LEVEL)
    
    (map-set chakra-healing-sessions
      {user: tx-sender, session-id: session-id}
      {
        session-type: session-type,
        target-chakras: target-chakras,
        duration-minutes: duration,
        effectiveness-score: effectiveness,
        before-balance: before-balance,
        after-balance: after-balance,
        timestamp: stacks-block-height,
        practitioner-notes: notes
      }
    )
    
    ;; Update profile with new optimization session count
    (map-set chakra-profiles
      {user: tx-sender}
      (merge profile {optimization-sessions: (+ (get optimization-sessions profile) u1)})
    )
    
    (var-set next-session-id (+ session-id u1))
    (ok session-id)
  )
)

;; Read-only functions
(define-read-only (get-chakra-profile (user principal))
  (ok (map-get? chakra-profiles {user: user}))
)

(define-read-only (get-chakra-reading (user principal) (reading-id uint))
  (ok (map-get? chakra-readings {user: user, reading-id: reading-id}))
)

(define-read-only (get-alignment-recommendation (user principal) (rec-id uint))
  (ok (map-get? alignment-recommendations {user: user, recommendation-id: rec-id}))
)

(define-read-only (get-healing-session (user principal) (session-id uint))
  (ok (map-get? chakra-healing-sessions {user: user, session-id: session-id}))
)

(define-read-only (get-system-overview)
  (ok {
    total-profiles: (var-get total-profiles),
    next-reading-id: (var-get next-reading-id),
    next-recommendation-id: (var-get next-recommendation-id),
    next-session-id: (var-get next-session-id),
    system-active: (var-get system-active)
  })
)

(define-read-only (analyze-chakra-balance (user principal))
  (let ((profile (unwrap! (map-get? chakra-profiles {user: user}) ERR_NOT_FOUND)))
    (ok {
      overall-balance: (get overall-balance profile),
      total-assessments: (get total-assessments profile),
      optimization-sessions: (get optimization-sessions profile),
      balance-category: (if (> (get overall-balance profile) u800) "excellent"
                          (if (> (get overall-balance profile) u600) "good"
                            (if (> (get overall-balance profile) u400) "fair"
                              "needs-attention"
                            )
                          )
                        ),
      last-assessment: (get last-assessment profile)
    })
  )
)

