;; Emergency Shelter Management Contract
;; Manages allocation of shelter space and resources during disasters

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u400))
(define-constant ERR-INVALID-INPUT (err u401))
(define-constant ERR-SHELTER-NOT-FOUND (err u402))
(define-constant ERR-REQUEST-NOT-FOUND (err u403))
(define-constant ERR-INSUFFICIENT-CAPACITY (err u404))

;; Data Variables
(define-data-var next-shelter-id uint u1)
(define-data-var next-request-id uint u1)

;; Data Maps
(define-map emergency-shelters
  { shelter-id: uint }
  {
    name: (string-ascii 100),
    location: (string-ascii 100),
    total-capacity: uint,
    current-occupancy: uint,
    available-resources: (string-ascii 200),
    shelter-type: (string-ascii 30),
    contact-info: (string-ascii 100),
    manager: principal,
    status: (string-ascii 20),
    created-at: uint,
    last-updated: uint
  }
)

(define-map shelter-requests
  { request-id: uint }
  {
    requester: principal,
    family-size: uint,
    special-needs: (string-ascii 200),
    preferred-location: (string-ascii 100),
    urgency-level: uint,
    status: (string-ascii 20),
    assigned-shelter-id: (optional uint),
    requested-at: uint,
    assigned-at: (optional uint)
  }
)

(define-map shelter-assignments
  { assignment-id: uint }
  {
    shelter-id: uint,
    request-id: uint,
    occupant-count: uint,
    check-in-date: uint,
    expected-checkout: (optional uint),
    actual-checkout: (optional uint),
    status: (string-ascii 20)
  }
)

(define-map authorized-managers principal bool)
(define-map shelter-operators principal uint)

;; Authorization Functions
(define-public (add-authorized-manager (manager principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (ok (map-set authorized-managers manager true))
  )
)

(define-public (register-shelter-operator (operator principal) (shelter-id uint))
  (begin
    (asserts! (default-to false (map-get? authorized-managers tx-sender)) ERR-NOT-AUTHORIZED)
    (asserts! (is-some (map-get? emergency-shelters { shelter-id: shelter-id })) ERR-SHELTER-NOT-FOUND)
    (ok (map-set shelter-operators operator shelter-id))
  )
)

;; Core Functions
(define-public (register-shelter (name (string-ascii 100)) (location (string-ascii 100)) (total-capacity uint) (available-resources (string-ascii 200)) (shelter-type (string-ascii 30)) (contact-info (string-ascii 100)))
  (let
    (
      (shelter-id (var-get next-shelter-id))
      (current-block-height block-height)
    )
    (asserts! (default-to false (map-get? authorized-managers tx-sender)) ERR-NOT-AUTHORIZED)
    (asserts! (> (len name) u0) ERR-INVALID-INPUT)
    (asserts! (> (len location) u0) ERR-INVALID-INPUT)
    (asserts! (> total-capacity u0) ERR-INVALID-INPUT)

    (map-set emergency-shelters
      { shelter-id: shelter-id }
      {
        name: name,
        location: location,
        total-capacity: total-capacity,
        current-occupancy: u0,
        available-resources: available-resources,
        shelter-type: shelter-type,
        contact-info: contact-info,
        manager: tx-sender,
        status: "active",
        created-at: current-block-height,
        last-updated: current-block-height
      }
    )

    (var-set next-shelter-id (+ shelter-id u1))
    (ok shelter-id)
  )
)

(define-public (request-shelter-space (family-size uint) (special-needs (string-ascii 200)) (preferred-location (string-ascii 100)) (urgency-level uint))
  (let
    (
      (request-id (var-get next-request-id))
      (current-block-height block-height)
    )
    (asserts! (> family-size u0) ERR-INVALID-INPUT)
    (asserts! (<= urgency-level u5) ERR-INVALID-INPUT)

    (map-set shelter-requests
      { request-id: request-id }
      {
        requester: tx-sender,
        family-size: family-size,
        special-needs: special-needs,
        preferred-location: preferred-location,
        urgency-level: urgency-level,
        status: "pending",
        assigned-shelter-id: none,
        requested-at: current-block-height,
        assigned-at: none
      }
    )

    (var-set next-request-id (+ request-id u1))
    (ok request-id)
  )
)

(define-public (assign-shelter-space (request-id uint) (shelter-id uint))
  (let
    (
      (request-data (unwrap! (map-get? shelter-requests { request-id: request-id }) ERR-REQUEST-NOT-FOUND))
      (shelter-data (unwrap! (map-get? emergency-shelters { shelter-id: shelter-id }) ERR-SHELTER-NOT-FOUND))
      (available-space (- (get total-capacity shelter-data) (get current-occupancy shelter-data)))
      (current-block-height block-height)
      (assignment-id (var-get next-request-id))
    )
    (asserts! (default-to false (map-get? authorized-managers tx-sender)) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get status request-data) "pending") ERR-INVALID-INPUT)
    (asserts! (>= available-space (get family-size request-data)) ERR-INSUFFICIENT-CAPACITY)

    ;; Update request status
    (map-set shelter-requests
      { request-id: request-id }
      (merge request-data {
        status: "assigned",
        assigned-shelter-id: (some shelter-id),
        assigned-at: (some current-block-height)
      })
    )

    ;; Update shelter occupancy
    (map-set emergency-shelters
      { shelter-id: shelter-id }
      (merge shelter-data {
        current-occupancy: (+ (get current-occupancy shelter-data) (get family-size request-data)),
        last-updated: current-block-height
      })
    )

    ;; Create assignment record
    (map-set shelter-assignments
      { assignment-id: assignment-id }
      {
        shelter-id: shelter-id,
        request-id: request-id,
        occupant-count: (get family-size request-data),
        check-in-date: current-block-height,
        expected-checkout: none,
        actual-checkout: none,
        status: "active"
      }
    )

    (ok assignment-id)
  )
)

(define-public (update-shelter-capacity (shelter-id uint) (new-total-capacity uint) (new-available-resources (string-ascii 200)))
  (let
    (
      (shelter-data (unwrap! (map-get? emergency-shelters { shelter-id: shelter-id }) ERR-SHELTER-NOT-FOUND))
      (current-block-height block-height)
    )
    (asserts! (or (is-eq tx-sender (get manager shelter-data)) (is-eq (map-get? shelter-operators tx-sender) (some shelter-id))) ERR-NOT-AUTHORIZED)
    (asserts! (>= new-total-capacity (get current-occupancy shelter-data)) ERR-INVALID-INPUT)

    (map-set emergency-shelters
      { shelter-id: shelter-id }
      (merge shelter-data {
        total-capacity: new-total-capacity,
        available-resources: new-available-resources,
        last-updated: current-block-height
      })
    )

    (ok true)
  )
)

(define-public (checkout-from-shelter (assignment-id uint))
  (let
    (
      (assignment-data (unwrap! (map-get? shelter-assignments { assignment-id: assignment-id }) ERR-REQUEST-NOT-FOUND))
      (shelter-data (unwrap! (map-get? emergency-shelters { shelter-id: (get shelter-id assignment-data) }) ERR-SHELTER-NOT-FOUND))
      (current-block-height block-height)
    )
    (asserts! (or (default-to false (map-get? authorized-managers tx-sender)) (is-eq (map-get? shelter-operators tx-sender) (some (get shelter-id assignment-data)))) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get status assignment-data) "active") ERR-INVALID-INPUT)

    ;; Update assignment status
    (map-set shelter-assignments
      { assignment-id: assignment-id }
      (merge assignment-data {
        status: "completed",
        actual-checkout: (some current-block-height)
      })
    )

    ;; Update shelter occupancy
    (map-set emergency-shelters
      { shelter-id: (get shelter-id assignment-data) }
      (merge shelter-data {
        current-occupancy: (- (get current-occupancy shelter-data) (get occupant-count assignment-data)),
        last-updated: current-block-height
      })
    )

    (ok true)
  )
)

(define-public (update-shelter-status (shelter-id uint) (new-status (string-ascii 20)))
  (let
    (
      (shelter-data (unwrap! (map-get? emergency-shelters { shelter-id: shelter-id }) ERR-SHELTER-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender (get manager shelter-data)) ERR-NOT-AUTHORIZED)

    (map-set emergency-shelters
      { shelter-id: shelter-id }
      (merge shelter-data {
        status: new-status,
        last-updated: block-height
      })
    )

    (ok true)
  )
)

;; Read-only Functions
(define-read-only (get-shelter-info (shelter-id uint))
  (map-get? emergency-shelters { shelter-id: shelter-id })
)

(define-read-only (get-shelter-request (request-id uint))
  (map-get? shelter-requests { request-id: request-id })
)

(define-read-only (get-assignment-info (assignment-id uint))
  (map-get? shelter-assignments { assignment-id: assignment-id })
)

(define-read-only (get-available-capacity (shelter-id uint))
  (match (map-get? emergency-shelters { shelter-id: shelter-id })
    shelter-data (- (get total-capacity shelter-data) (get current-occupancy shelter-data))
    u0
  )
)

(define-read-only (is-shelter-available (shelter-id uint) (required-space uint))
  (>= (get-available-capacity shelter-id) required-space)
)

(define-read-only (is-authorized-manager (manager principal))
  (default-to false (map-get? authorized-managers manager))
)

;; Initialize contract
(map-set authorized-managers CONTRACT-OWNER true)
