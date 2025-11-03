;; badge-controller
;; Controller handling business logic for badge, upgrades and permissions

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-unauthorized (err u202))
(define-constant err-invalid-input (err u203))
(define-constant err-already-exists (err u204))
(define-constant err-not-issuer (err u205))
(define-constant err-badge-revoked (err u206))
(define-constant err-not-controller (err u207))
(define-constant err-invalid-permissions (err u208))

;; Data Variables
(define-data-var contract-admin principal contract-owner)
(define-data-var badge-type-counter uint u0)
(define-data-var badge-counter uint u0)
(define-data-var paused bool false)
(define-data-var upgrade-enabled bool true)

;; Data Maps
(define-map badge-types uint
  {
    name: (string-ascii 50),
    description: (string-ascii 200),
    issuer: principal,
    created-at: uint,
    active: bool,
    total-issued: uint,
    revocable: bool,
    transferable: bool
  }
)

(define-map badges uint
  {
    badge-type-id: uint,
    holder: principal,
    issued-at: uint,
    issued-by: principal,
    revoked: bool,
    revoked-at: (optional uint),
    metadata-uri: (optional (string-ascii 200))
  }
)

(define-map user-badges {holder: principal, badge-type-id: uint}
  {
    badge-id: uint,
    active: bool
  }
)

(define-map controllers principal
  {
    active: bool,
    can-create-types: bool,
    can-issue: bool,
    can-revoke: bool,
    added-at: uint
  }
)

(define-map badge-type-permissions {badge-type-id: uint, controller: principal}
  {
    can-issue: bool,
    can-revoke: bool
  }
)

(define-map holder-stats principal
  {
    total-badges: uint,
    active-badges: uint,
    revoked-badges: uint
  }
)

;; Private Functions
(define-private (is-controller (user principal))
  (match (map-get? controllers user)
    controller-data (get active controller-data)
    false
  )
)

(define-private (can-issue-badge (user principal) (badge-type-id uint))
  (or
    (is-eq user (var-get contract-admin))
    (match (map-get? badge-type-permissions {badge-type-id: badge-type-id, controller: user})
      perms (get can-issue perms)
      false
    )
  )
)

(define-private (can-revoke-badge (user principal) (badge-type-id uint))
  (or
    (is-eq user (var-get contract-admin))
    (match (map-get? badge-type-permissions {badge-type-id: badge-type-id, controller: user})
      perms (get can-revoke perms)
      false
    )
  )
)

(define-private (update-holder-stats (holder principal) (active-change int) (revoked-change int))
  (let
    (
      (current-stats (default-to
        {total-badges: u0, active-badges: u0, revoked-badges: u0}
        (map-get? holder-stats holder)
      ))
      (new-active (if (>= active-change 0)
        (+ (get active-badges current-stats) (to-uint active-change))
        (- (get active-badges current-stats) (to-uint (* active-change -1)))
      ))
      (new-revoked (if (>= revoked-change 0)
        (+ (get revoked-badges current-stats) (to-uint revoked-change))
        (- (get revoked-badges current-stats) (to-uint (* revoked-change -1)))
      ))
    )
    (map-set holder-stats holder
      {
        total-badges: (+ (get total-badges current-stats) u1),
        active-badges: new-active,
        revoked-badges: new-revoked
      }
    )
  )
)

;; Read Only Functions
(define-read-only (get-badge-type (badge-type-id uint))
  (map-get? badge-types badge-type-id)
)

(define-read-only (get-badge (badge-id uint))
  (map-get? badges badge-id)
)

(define-read-only (get-user-badge (holder principal) (badge-type-id uint))
  (map-get? user-badges {holder: holder, badge-type-id: badge-type-id})
)

(define-read-only (get-controller (controller principal))
  (map-get? controllers controller)
)

(define-read-only (get-badge-type-permission (badge-type-id uint) (controller principal))
  (map-get? badge-type-permissions {badge-type-id: badge-type-id, controller: controller})
)

(define-read-only (get-holder-stats (holder principal))
  (map-get? holder-stats holder)
)

(define-read-only (get-contract-admin)
  (var-get contract-admin)
)

(define-read-only (get-badge-type-counter)
  (var-get badge-type-counter)
)

(define-read-only (get-badge-counter)
  (var-get badge-counter)
)

(define-read-only (is-paused)
  (var-get paused)
)

(define-read-only (is-upgrade-enabled)
  (var-get upgrade-enabled)
)

(define-read-only (verify-badge (badge-id uint) (holder principal))
  (match (map-get? badges badge-id)
    badge-data
      (ok {
        valid: (and (is-eq (get holder badge-data) holder) (not (get revoked badge-data))),
        badge-type-id: (get badge-type-id badge-data),
        issued-at: (get issued-at badge-data),
        revoked: (get revoked badge-data)
      })
    err-not-found
  )
)

(define-read-only (has-active-badge (holder principal) (badge-type-id uint))
  (match (map-get? user-badges {holder: holder, badge-type-id: badge-type-id})
    badge-data (ok (get active badge-data))
    (ok false)
  )
)

;; Public Functions

;; Admin Functions
(define-public (set-contract-admin (new-admin principal))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-admin)) err-owner-only)
    (var-set contract-admin new-admin)
    (ok true)
  )
)

(define-public (set-paused (paused-state bool))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-admin)) err-owner-only)
    (var-set paused paused-state)
    (ok true)
  )
)

(define-public (set-upgrade-enabled (enabled bool))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-admin)) err-owner-only)
    (var-set upgrade-enabled enabled)
    (ok true)
  )
)

;; Controller Management
(define-public (add-controller (controller principal) (can-create bool) (can-issue-param bool) (can-revoke-param bool))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-admin)) err-owner-only)
    (map-set controllers controller
      {
        active: true,
        can-create-types: can-create,
        can-issue: can-issue-param,
        can-revoke: can-revoke-param,
        added-at: stacks-block-height
      }
    )
    (ok true)
  )
)

(define-public (remove-controller (controller principal))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-admin)) err-owner-only)
    (match (map-get? controllers controller)
      controller-data
        (begin
          (map-set controllers controller
            (merge controller-data {active: false})
          )
          (ok true)
        )
      err-not-found
    )
  )
)

;; Badge Type Management
(define-public (create-badge-type (name (string-ascii 50)) (description (string-ascii 200)) (revocable bool) (transferable bool))
  (let
    (
      (badge-type-id (+ (var-get badge-type-counter) u1))
      (controller-data (map-get? controllers tx-sender))
    )
    (asserts! (not (var-get paused)) err-unauthorized)
    (asserts! (or
      (is-eq tx-sender (var-get contract-admin))
      (match controller-data
        data (and (get active data) (get can-create-types data))
        false
      )
    ) err-not-controller)
    
    (map-set badge-types badge-type-id
      {
        name: name,
        description: description,
        issuer: tx-sender,
        created-at: stacks-block-height,
        active: true,
        total-issued: u0,
        revocable: revocable,
        transferable: transferable
      }
    )
    
    (var-set badge-type-counter badge-type-id)
    (ok badge-type-id)
  )
)

(define-public (set-badge-type-active (badge-type-id uint) (active bool))
  (let
    (
      (badge-type (unwrap! (map-get? badge-types badge-type-id) err-not-found))
    )
    (asserts! (is-eq tx-sender (var-get contract-admin)) err-owner-only)
    (map-set badge-types badge-type-id
      (merge badge-type {active: active})
    )
    (ok true)
  )
)

;; Badge Type Permissions
(define-public (grant-badge-permissions (badge-type-id uint) (controller principal) (can-issue-param bool) (can-revoke-param bool))
  (let
    (
      (badge-type (unwrap! (map-get? badge-types badge-type-id) err-not-found))
    )
    (asserts! (or
      (is-eq tx-sender (var-get contract-admin))
      (is-eq tx-sender (get issuer badge-type))
    ) err-unauthorized)
    
    (map-set badge-type-permissions {badge-type-id: badge-type-id, controller: controller}
      {
        can-issue: can-issue-param,
        can-revoke: can-revoke-param
      }
    )
    (ok true)
  )
)

;; Badge Issuance
(define-public (issue-badge (badge-type-id uint) (holder principal) (metadata-uri (optional (string-ascii 200))))
  (let
    (
      (badge-type (unwrap! (map-get? badge-types badge-type-id) err-not-found))
      (badge-id (+ (var-get badge-counter) u1))
      (existing-user-badge (map-get? user-badges {holder: holder, badge-type-id: badge-type-id}))
    )
    (asserts! (not (var-get paused)) err-unauthorized)
    (asserts! (get active badge-type) err-not-found)
    (asserts! (can-issue-badge tx-sender badge-type-id) err-not-issuer)
    
    ;; Check if user already has this badge type
    (asserts! (match existing-user-badge
      existing-badge (not (get active existing-badge))
      true
    ) err-already-exists)
    
    (map-set badges badge-id
      {
        badge-type-id: badge-type-id,
        holder: holder,
        issued-at: stacks-block-height,
        issued-by: tx-sender,
        revoked: false,
        revoked-at: none,
        metadata-uri: metadata-uri
      }
    )
    
    (map-set user-badges {holder: holder, badge-type-id: badge-type-id}
      {
        badge-id: badge-id,
        active: true
      }
    )
    
    (map-set badge-types badge-type-id
      (merge badge-type {total-issued: (+ (get total-issued badge-type) u1)})
    )
    
    (update-holder-stats holder 1 0)
    
    (var-set badge-counter badge-id)
    (ok badge-id)
  )
)

;; Badge Revocation
(define-public (revoke-badge (badge-id uint))
  (let
    (
      (badge-data (unwrap! (map-get? badges badge-id) err-not-found))
      (badge-type (unwrap! (map-get? badge-types (get badge-type-id badge-data)) err-not-found))
      (holder (get holder badge-data))
    )
    (asserts! (not (get revoked badge-data)) err-badge-revoked)
    (asserts! (get revocable badge-type) err-unauthorized)
    (asserts! (can-revoke-badge tx-sender (get badge-type-id badge-data)) err-unauthorized)
    
    (map-set badges badge-id
      (merge badge-data {revoked: true, revoked-at: (some stacks-block-height)})
    )
    
    (map-set user-badges {holder: holder, badge-type-id: (get badge-type-id badge-data)}
      {badge-id: badge-id, active: false}
    )
    
    (update-holder-stats holder -1 1)
    
    (ok true)
  )
)

;; Badge Transfer
(define-public (transfer-badge (badge-id uint) (new-holder principal))
  (let
    (
      (badge-data (unwrap! (map-get? badges badge-id) err-not-found))
      (badge-type (unwrap! (map-get? badge-types (get badge-type-id badge-data)) err-not-found))
      (old-holder (get holder badge-data))
    )
    (asserts! (is-eq tx-sender old-holder) err-unauthorized)
    (asserts! (not (get revoked badge-data)) err-badge-revoked)
    (asserts! (get transferable badge-type) err-unauthorized)
    
    ;; Remove from old holder
    (map-delete user-badges {holder: old-holder, badge-type-id: (get badge-type-id badge-data)})
    (update-holder-stats old-holder -1 0)
    
    ;; Add to new holder
    (map-set badges badge-id
      (merge badge-data {holder: new-holder})
    )
    
    (map-set user-badges {holder: new-holder, badge-type-id: (get badge-type-id badge-data)}
      {badge-id: badge-id, active: true}
    )
    
    (update-holder-stats new-holder 1 0)
    
    (ok true)
  )
)

