;; Financial Services Chatbot Training Smart Contract
;; Manages conversation design, training modules, performance metrics, and quality assurance

(define-constant ERR-UNAUTHORIZED (err u100))
(define-constant ERR-NOT-FOUND (err u101))
(define-constant ERR-INVALID-SCORE (err u102))
(define-constant ERR-MODULE-INCOMPLETE (err u103))

(define-data-var module-counter uint u0)
(define-data-var conversation-counter uint u0)
(define-data-var owner principal tx-sender)

(define-map training-modules
  { module-id: uint }
  { module-name: (string-ascii 100),
    category: (string-ascii 50),
    difficulty-level: uint,
    created-by: principal,
    completion-rate: uint }
)

(define-map conversations
  { conversation-id: uint }
  { scenario-description: (string-ascii 256),
    module-id: uint,
    quality-score: uint,
    response-optimization: (string-ascii 150),
    recorded-by: principal }
)

(define-map trainee-progress
  { trainee-principal: principal }
  { modules-completed: uint,
    total-performance-score: uint,
    last-updated: uint,
    certification-level: uint }
)

(define-public (create-training-module (module-name (string-ascii 100))
                                       (category (string-ascii 50))
                                       (difficulty uint))
  (let ((mod-id (var-get module-counter)))
    (if (and (> difficulty u0) (<= difficulty u5))
      (begin
        (map-insert training-modules
          { module-id: mod-id }
          { module-name: module-name,
            category: category,
            difficulty-level: difficulty,
            created-by: tx-sender,
            completion-rate: u0 })
        (var-set module-counter (+ mod-id u1))
        (ok mod-id))
      ERR-INVALID-SCORE)))

(define-public (record-conversation (scenario-desc (string-ascii 256))
                                    (module-id uint)
                                    (quality-score uint)
                                    (response-opt (string-ascii 150)))
  (let ((conv-id (var-get conversation-counter))
        (module (map-get? training-modules { module-id: module-id })))
    (if (and (is-some module) (>= quality-score u0) (<= quality-score u100))
      (begin
        (map-insert conversations
          { conversation-id: conv-id }
          { scenario-description: scenario-desc,
            module-id: module-id,
            quality-score: quality-score,
            response-optimization: response-opt,
            recorded-by: tx-sender })
        (var-set conversation-counter (+ conv-id u1))
        (ok conv-id))
      ERR-INVALID-SCORE)))

(define-public (update-trainee-progress (modules-completed uint)
                                        (performance-score uint))
  (let ((trainee-data (map-get? trainee-progress { trainee-principal: tx-sender })))
    (if (and (>= performance-score u0) (<= performance-score u100))
      (begin
        (map-insert trainee-progress
          { trainee-principal: tx-sender }
          { modules-completed: modules-completed,
            total-performance-score: performance-score,
            last-updated: u0,
            certification-level: (/ performance-score u20) })
        (ok true))
      ERR-INVALID-SCORE)))

(define-read-only (get-training-module (module-id uint))
  (map-get? training-modules { module-id: module-id }))

(define-read-only (get-conversation (conversation-id uint))
  (map-get? conversations { conversation-id: conversation-id }))

(define-read-only (get-trainee-progress (trainee principal))
  (map-get? trainee-progress { trainee-principal: trainee }))

(define-read-only (get-module-count)
  (var-get module-counter))

(define-read-only (get-conversation-count)
  (var-get conversation-counter))

