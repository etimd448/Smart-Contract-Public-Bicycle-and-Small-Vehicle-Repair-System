;; Mobile Repair Service Oversight Contract
;; Regulates traveling bicycle repair services and mobile mechanics

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-INVALID-INPUT (err u101))
(define-constant ERR-NOT-FOUND (err u102))
(define-constant ERR-ALREADY-EXISTS (err u103))
(define-constant ERR-EXPIRED (err u104))

;; Data Variables
(define-data-var registration-fee uint u500000) ;; 0.5 STX in microSTX
(define-data-var next-service-id uint u1)
(define-data-var next-booking-id uint u1)

;; Data Maps
(define-map mobile-services
  { service-id: uint }
  {
    operator: principal,
    service-name: (string-ascii 100),
    license-id: uint,
    registration-date: uint,
    service-areas: (string-ascii 500),
    contact-phone: (string-ascii 20),
    vehicle-info: (string-ascii 200),
    status: (string-ascii 20),
    rating: uint,
    total-jobs: uint
  }
)

(define-map service-bookings
  { booking-id: uint }
  {
    service-id: uint,
    customer: principal,
    bicycle-id: (string-ascii 50),
    service-location: (string-ascii 200),
    scheduled-time: uint,
    completion-time: uint,
    service-type: (string-ascii 100),
    cost: uint,
    status: (string-ascii 20),
    customer-rating: uint
  }
)

(define-map service-schedules
  { service-id: uint }
  {
    available-slots: (list 100 uint),
    booked-slots: (list 100 uint),
    last-updated: uint
  }
)

(define-map customer-feedback
  { booking-id: uint }
  {
    rating: uint,
    comments: (string-ascii 500),
    feedback-date: uint,
    verified: bool
  }
)

(define-map service-performance
  { service-id: uint }
  {
    completed-jobs: uint,
    cancelled-jobs: uint,
    average-rating: uint,
    total-revenue: uint,
    last-active: uint
  }
)

;; Read-only functions
(define-read-only (get-mobile-service (service-id uint))
  (map-get? mobile-services { service-id: service-id })
)

(define-read-only (get-booking (booking-id uint))
  (map-get? service-bookings { booking-id: booking-id })
)

(define-read-only (get-service-schedule (service-id uint))
  (map-get? service-schedules { service-id: service-id })
)

(define-read-only (get-customer-feedback (booking-id uint))
  (map-get? customer-feedback { booking-id: booking-id })
)

(define-read-only (get-service-performance (service-id uint))
  (map-get? service-performance { service-id: service-id })
)

(define-read-only (is-service-active (service-id uint))
  (match (map-get? mobile-services { service-id: service-id })
    service-data (is-eq (get status service-data) "active")
    false
  )
)

(define-read-only (get-registration-fee)
  (var-get registration-fee)
)

;; Public functions
(define-public (register-mobile-service
  (service-name (string-ascii 100))
  (license-id uint)
  (service-areas (string-ascii 500))
  (contact-phone (string-ascii 20))
  (vehicle-info (string-ascii 200))
)
  (let
    (
      (service-id (var-get next-service-id))
      (fee (var-get registration-fee))
    )
    (asserts! (> (len service-name) u0) ERR-INVALID-INPUT)
    (asserts! (> (len service-areas) u0) ERR-INVALID-INPUT)
    (asserts! (> (len contact-phone) u0) ERR-INVALID-INPUT)

    ;; Transfer registration fee
    (try! (stx-transfer? fee tx-sender CONTRACT-OWNER))

    (map-set mobile-services
      { service-id: service-id }
      {
        operator: tx-sender,
        service-name: service-name,
        license-id: license-id,
        registration-date: block-height,
        service-areas: service-areas,
        contact-phone: contact-phone,
        vehicle-info: vehicle-info,
        status: "pending",
        rating: u0,
        total-jobs: u0
      }
    )

    (map-set service-schedules
      { service-id: service-id }
      {
        available-slots: (list),
        booked-slots: (list),
        last-updated: block-height
      }
    )

    (map-set service-performance
      { service-id: service-id }
      {
        completed-jobs: u0,
        cancelled-jobs: u0,
        average-rating: u0,
        total-revenue: u0,
        last-active: block-height
      }
    )

    (var-set next-service-id (+ service-id u1))

    (ok service-id)
  )
)

(define-public (approve-mobile-service (service-id uint))
  (let
    (
      (service-data (unwrap! (map-get? mobile-services { service-id: service-id }) ERR-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get status service-data) "pending") ERR-INVALID-INPUT)

    (map-set mobile-services
      { service-id: service-id }
      (merge service-data { status: "active" })
    )

    (ok true)
  )
)

(define-public (book-service
  (service-id uint)
  (bicycle-id (string-ascii 50))
  (service-location (string-ascii 200))
  (scheduled-time uint)
  (service-type (string-ascii 100))
  (cost uint)
)
  (let
    (
      (booking-id (var-get next-booking-id))
      (service-data (unwrap! (map-get? mobile-services { service-id: service-id }) ERR-NOT-FOUND))
      (schedule-data (unwrap! (map-get? service-schedules { service-id: service-id }) ERR-NOT-FOUND))
    )
    (asserts! (is-eq (get status service-data) "active") ERR-INVALID-INPUT)
    (asserts! (> (len bicycle-id) u0) ERR-INVALID-INPUT)
    (asserts! (> scheduled-time block-height) ERR-INVALID-INPUT)
    (asserts! (> cost u0) ERR-INVALID-INPUT)

    ;; Transfer service cost
    (try! (stx-transfer? cost tx-sender (get operator service-data)))

    (map-set service-bookings
      { booking-id: booking-id }
      {
        service-id: service-id,
        customer: tx-sender,
        bicycle-id: bicycle-id,
        service-location: service-location,
        scheduled-time: scheduled-time,
        completion-time: u0,
        service-type: service-type,
        cost: cost,
        status: "booked",
        customer-rating: u0
      }
    )

    ;; Update schedule
    (map-set service-schedules
      { service-id: service-id }
      (merge schedule-data {
        booked-slots: (unwrap! (as-max-len? (append (get booked-slots schedule-data) scheduled-time) u100) ERR-INVALID-INPUT),
        last-updated: block-height
      })
    )

    (var-set next-booking-id (+ booking-id u1))

    (ok booking-id)
  )
)

(define-public (complete-service (booking-id uint))
  (let
    (
      (booking-data (unwrap! (map-get? service-bookings { booking-id: booking-id }) ERR-NOT-FOUND))
      (service-data (unwrap! (map-get? mobile-services { service-id: (get service-id booking-data) }) ERR-NOT-FOUND))
      (performance-data (unwrap! (map-get? service-performance { service-id: (get service-id booking-data) }) ERR-NOT-FOUND))
    )
    (asserts! (is-eq (get operator service-data) tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get status booking-data) "booked") ERR-INVALID-INPUT)

    (map-set service-bookings
      { booking-id: booking-id }
      (merge booking-data {
        status: "completed",
        completion-time: block-height
      })
    )

    ;; Update service stats
    (map-set mobile-services
      { service-id: (get service-id booking-data) }
      (merge service-data { total-jobs: (+ (get total-jobs service-data) u1) })
    )

    ;; Update performance
    (map-set service-performance
      { service-id: (get service-id booking-data) }
      (merge performance-data {
        completed-jobs: (+ (get completed-jobs performance-data) u1),
        total-revenue: (+ (get total-revenue performance-data) (get cost booking-data)),
        last-active: block-height
      })
    )

    (ok true)
  )
)

(define-public (cancel-booking (booking-id uint))
  (let
    (
      (booking-data (unwrap! (map-get? service-bookings { booking-id: booking-id }) ERR-NOT-FOUND))
      (service-data (unwrap! (map-get? mobile-services { service-id: (get service-id booking-data) }) ERR-NOT-FOUND))
      (performance-data (unwrap! (map-get? service-performance { service-id: (get service-id booking-data) }) ERR-NOT-FOUND))
    )
    (asserts! (or (is-eq (get customer booking-data) tx-sender) (is-eq (get operator service-data) tx-sender)) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get status booking-data) "booked") ERR-INVALID-INPUT)

    ;; Refund customer (minus small cancellation fee)
    (let ((refund-amount (- (get cost booking-data) u10000))) ;; 0.01 STX cancellation fee
      (try! (stx-transfer? refund-amount (get operator service-data) (get customer booking-data)))
    )

    (map-set service-bookings
      { booking-id: booking-id }
      (merge booking-data { status: "cancelled" })
    )

    ;; Update performance
    (map-set service-performance
      { service-id: (get service-id booking-data) }
      (merge performance-data { cancelled-jobs: (+ (get cancelled-jobs performance-data) u1) })
    )

    (ok true)
  )
)

(define-public (rate-service (booking-id uint) (rating uint) (comments (string-ascii 500)))
  (let
    (
      (booking-data (unwrap! (map-get? service-bookings { booking-id: booking-id }) ERR-NOT-FOUND))
      (service-data (unwrap! (map-get? mobile-services { service-id: (get service-id booking-data) }) ERR-NOT-FOUND))
      (performance-data (unwrap! (map-get? service-performance { service-id: (get service-id booking-data) }) ERR-NOT-FOUND))
    )
    (asserts! (is-eq (get customer booking-data) tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get status booking-data) "completed") ERR-INVALID-INPUT)
    (asserts! (and (>= rating u1) (<= rating u5)) ERR-INVALID-INPUT)
    (asserts! (is-eq (get customer-rating booking-data) u0) ERR-ALREADY-EXISTS)

    ;; Update booking with rating
    (map-set service-bookings
      { booking-id: booking-id }
      (merge booking-data { customer-rating: rating })
    )

    ;; Store feedback
    (map-set customer-feedback
      { booking-id: booking-id }
      {
        rating: rating,
        comments: comments,
        feedback-date: block-height,
        verified: true
      }
    )

    ;; Update service average rating
    (let
      (
        (total-jobs (get total-jobs service-data))
        (current-rating (get rating service-data))
        (new-average (if (> total-jobs u0)
                       (/ (+ (* current-rating (- total-jobs u1)) rating) total-jobs)
                       rating))
      )
      (map-set mobile-services
        { service-id: (get service-id booking-data) }
        (merge service-data { rating: new-average })
      )

      (map-set service-performance
        { service-id: (get service-id booking-data) }
        (merge performance-data { average-rating: new-average })
      )
    )

    (ok true)
  )
)

(define-public (suspend-service (service-id uint))
  (let
    (
      (service-data (unwrap! (map-get? mobile-services { service-id: service-id }) ERR-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get status service-data) "active") ERR-INVALID-INPUT)

    (map-set mobile-services
      { service-id: service-id }
      (merge service-data { status: "suspended" })
    )

    (ok true)
  )
)

(define-public (update-registration-fee (new-fee uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (> new-fee u0) ERR-INVALID-INPUT)
    (var-set registration-fee new-fee)
    (ok true)
  )
)
