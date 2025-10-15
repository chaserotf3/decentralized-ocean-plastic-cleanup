;; Plastic Cleanup Coordinator
;; Coordinate ocean plastic cleanup efforts, verify plastic collection amounts, track cleanup vessel locations,
;; manage collection logistics, and optimize cleanup route efficiency

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-UNAUTHORIZED (err u300))
(define-constant ERR-NOT-FOUND (err u301))
(define-constant ERR-INVALID-PARAMS (err u302))
(define-constant ERR-VESSEL-INACTIVE (err u303))
(define-constant ERR-COLLECTION-DISPUTED (err u304))
(define-constant ERR-INSUFFICIENT-CAPACITY (err u305))
(define-constant MIN-VESSEL-CAPACITY u1000) ;; Minimum 1000 kg capacity
(define-constant PLASTIC-TO-FUEL-RATE u2) ;; 2kg plastic = 1L fuel equivalent

;; Data Variables
(define-data-var next-vessel-id uint u1)
(define-data-var next-mission-id uint u1)
(define-data-var total-plastic-collected uint u0)
(define-data-var total-fuel-produced uint u0)

;; Data Maps
(define-map cleanup-vessels
  { vessel-id: uint }
  {
    vessel-name: (string-ascii 200),
    operator-address: principal,
    vessel-type: (string-ascii 50), ;; trawler, skimmer, collector, research
    capacity-kg: uint,
    current-location: { lat: int, lon: int },
    home-port: (string-ascii 100),
    crew-size: uint,
    equipment-specs: (string-ascii 500),
    registration-date: uint,
    last-maintenance: uint,
    vessel-status: (string-ascii 20), ;; active, maintenance, retired
    total-collected: uint,
    missions-completed: uint
  }
)

(define-map cleanup-missions
  { mission-id: uint }
  {
    vessel-id: uint,
    mission-name: (string-ascii 200),
    target-location: { lat: int, lon: int, radius: uint },
    estimated-plastic: uint,
    start-date: uint,
    end-date: uint,
    mission-status: (string-ascii 20), ;; planned, active, completed, aborted
    weather-conditions: (string-ascii 100),
    ocean-conditions: (string-ascii 100),
    mission-priority: uint, ;; 1-10 priority scale
    coordination-notes: (string-ascii 1000)
  }
)

(define-map plastic-collections
  { collection-id: uint }
  {
    vessel-id: uint,
    mission-id: uint,
    collection-timestamp: uint,
    location: { lat: int, lon: int },
    plastic-weight-kg: uint,
    plastic-types: (list 10 (string-ascii 50)), ;; PET, HDPE, PVC, etc.
    collection-method: (string-ascii 100),
    verification-hash: (buff 32), ;; IoT sensor data hash
    quality-grade: (string-ascii 20), ;; excellent, good, fair, poor
    processing-facility: (string-ascii 100),
    collection-status: (string-ascii 20) ;; verified, pending, disputed
  }
)

(define-map route-optimizations
  { optimization-id: uint }
  {
    vessel-ids: (list 20 uint),
    target-areas: (list 50 { lat: int, lon: int, priority: uint }),
    optimization-algorithm: (string-ascii 100),
    fuel-efficiency: uint, ;; km per liter
    time-efficiency: uint, ;; hours to complete
    plastic-density-map: (buff 1000), ;; Compressed density data
    weather-constraints: (list 10 (string-ascii 100)),
    optimization-date: uint,
    implementation-status: (string-ascii 20)
  }
)

(define-map collection-logistics
  { logistics-id: uint }
  {
    collection-id: uint,
    pickup-vessel: uint,
    transport-method: (string-ascii 100),
    processing-facility: (string-ascii 200),
    delivery-schedule: uint,
    transport-cost: uint,
    fuel-cost: uint,
    handling-requirements: (list 5 (string-ascii 100)),
    logistics-status: (string-ascii 20),
    completion-date: uint
  }
)

(define-map vessel-performance
  { vessel-id: uint, period: uint }
  {
    period-start: uint,
    period-end: uint,
    total-collections: uint,
    total-plastic-kg: uint,
    fuel-consumed: uint,
    operational-hours: uint,
    efficiency-score: uint, ;; kg plastic per hour
    maintenance-incidents: uint,
    crew-performance: uint,
    equipment-reliability: uint
  }
)

(define-map processing-facilities
  { facility-id: (string-ascii 100) }
  {
    facility-name: (string-ascii 200),
    location: { lat: int, lon: int },
    processing-capacity: uint, ;; kg per day
    plastic-types-accepted: (list 10 (string-ascii 50)),
    conversion-efficiency: uint, ;; percentage
    fuel-output-rate: uint, ;; liters per kg plastic
    operating-status: (string-ascii 20),
    quality-standards: (string-ascii 500)
  }
)

;; Private Functions
(define-private (calculate-fuel-equivalent (plastic-weight uint))
  (/ plastic-weight PLASTIC-TO-FUEL-RATE)
)

(define-private (verify-collection-data (vessel-id uint) (plastic-weight uint) (verification-hash (buff 32)))
  ;; Simplified verification - would integrate with IoT sensors
  (let (
    (vessel (unwrap! (map-get? cleanup-vessels { vessel-id: vessel-id }) false))
  )
    (and
      (is-eq (get vessel-status vessel) "active")
      (> plastic-weight u0)
      (<= plastic-weight (get capacity-kg vessel))
    )
  )
)

(define-private (calculate-efficiency-score (plastic-collected uint) (hours-worked uint))
  (if (> hours-worked u0)
    (/ plastic-collected hours-worked)
    u0
  )
)

(define-private (optimize-vessel-routes (vessel-ids (list 20 uint)) (target-areas (list 50 { lat: int, lon: int, priority: uint })))
  ;; Simplified route optimization - would use advanced algorithms
  (let (
    (total-vessels (len vessel-ids))
    (total-areas (len target-areas))
  )
    ;; Return basic efficiency estimate
    (if (> total-vessels u0)
      (/ (* total-areas u100) total-vessels)
      u0
    )
  )
)

(define-private (assign-mission-priority (estimated-plastic uint) (location-accessibility uint) (environmental-urgency uint))
  (let (
    (plastic-weight (if (>= estimated-plastic u10000) u4
                   (if (>= estimated-plastic u5000) u3
                   (if (>= estimated-plastic u1000) u2 u1))))
    (access-weight (/ location-accessibility u10))
    (urgency-weight (/ environmental-urgency u10))
  )
    (+ plastic-weight access-weight urgency-weight)
  )
)

;; Public Functions
(define-public (register-cleanup-vessel (vessel-name (string-ascii 200)) (vessel-type (string-ascii 50)) (capacity-kg uint) (home-port (string-ascii 100)) (crew-size uint))
  (let (
    (vessel-id (var-get next-vessel-id))
  )
    (asserts! (> (len vessel-name) u0) ERR-INVALID-PARAMS)
    (asserts! (>= capacity-kg MIN-VESSEL-CAPACITY) ERR-INSUFFICIENT-CAPACITY)
    (asserts! (> crew-size u0) ERR-INVALID-PARAMS)
    
    (map-set cleanup-vessels
      { vessel-id: vessel-id }
      {
        vessel-name: vessel-name,
        operator-address: tx-sender,
        vessel-type: vessel-type,
        capacity-kg: capacity-kg,
        current-location: { lat: 0, lon: 0 }, ;; Will be updated via GPS
        home-port: home-port,
        crew-size: crew-size,
        equipment-specs: "Standard cleanup equipment",
        registration-date: burn-block-height,
        last-maintenance: burn-block-height,
        vessel-status: "active",
        total-collected: u0,
        missions-completed: u0
      }
    )
    
    (var-set next-vessel-id (+ vessel-id u1))
    (ok vessel-id)
  )
)

(define-public (create-cleanup-mission (vessel-id uint) (mission-name (string-ascii 200)) (target-lat int) (target-lon int) (radius uint) (estimated-plastic uint))
  (let (
    (vessel (unwrap! (map-get? cleanup-vessels { vessel-id: vessel-id }) ERR-NOT-FOUND))
    (mission-id (var-get next-mission-id))
    (priority (assign-mission-priority estimated-plastic u50 u75)) ;; Mock accessibility and urgency
  )
    (asserts! (is-eq tx-sender (get operator-address vessel)) ERR-UNAUTHORIZED)
    (asserts! (is-eq (get vessel-status vessel) "active") ERR-VESSEL-INACTIVE)
    (asserts! (> estimated-plastic u0) ERR-INVALID-PARAMS)
    
    (map-set cleanup-missions
      { mission-id: mission-id }
      {
        vessel-id: vessel-id,
        mission-name: mission-name,
        target-location: { lat: target-lat, lon: target-lon, radius: radius },
        estimated-plastic: estimated-plastic,
        start-date: burn-block-height,
        end-date: u0, ;; To be set when mission completes
        mission-status: "planned",
        weather-conditions: "favorable",
        ocean-conditions: "calm",
        mission-priority: priority,
        coordination-notes: ""
      }
    )
    
    (var-set next-mission-id (+ mission-id u1))
    (ok mission-id)
  )
)

(define-public (submit-plastic-collection (vessel-id uint) (mission-id uint) (plastic-weight-kg uint) (location-lat int) (location-lon int) (verification-hash (buff 32)))
  (let (
    (vessel (unwrap! (map-get? cleanup-vessels { vessel-id: vessel-id }) ERR-NOT-FOUND))
    (mission (unwrap! (map-get? cleanup-missions { mission-id: mission-id }) ERR-NOT-FOUND))
    (collection-id (+ (* vessel-id u1000000) burn-block-height)) ;; Simple ID generation
  )
    (asserts! (is-eq tx-sender (get operator-address vessel)) ERR-UNAUTHORIZED)
    (asserts! (is-eq (get vessel-id mission) vessel-id) ERR-INVALID-PARAMS)
    (asserts! (verify-collection-data vessel-id plastic-weight-kg verification-hash) ERR-INVALID-PARAMS)
    
    (map-set plastic-collections
      { collection-id: collection-id }
      {
        vessel-id: vessel-id,
        mission-id: mission-id,
        collection-timestamp: burn-block-height,
        location: { lat: location-lat, lon: location-lon },
        plastic-weight-kg: plastic-weight-kg,
        plastic-types: (list "PET" "HDPE" "PP" "PS"), ;; Mock data
        collection-method: "surface-skimming",
        verification-hash: verification-hash,
        quality-grade: "good",
        processing-facility: "OceanTech Processing",
        collection-status: "verified"
      }
    )
    
    ;; Update vessel totals
    (map-set cleanup-vessels
      { vessel-id: vessel-id }
      (merge vessel {
        total-collected: (+ (get total-collected vessel) plastic-weight-kg)
      })
    )
    
    ;; Update global totals
    (var-set total-plastic-collected (+ (var-get total-plastic-collected) plastic-weight-kg))
    (var-set total-fuel-produced (+ (var-get total-fuel-produced) (calculate-fuel-equivalent plastic-weight-kg)))
    
    (ok collection-id)
  )
)

(define-public (optimize-cleanup-routes (vessel-ids (list 20 uint)) (target-areas (list 50 { lat: int, lon: int, priority: uint })))
  (let (
    (optimization-id (+ (fold + vessel-ids u0) burn-block-height)) ;; Simple ID
    (efficiency-score (optimize-vessel-routes vessel-ids target-areas))
  )
    ;; Only contract owner can optimize routes
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-UNAUTHORIZED)
    (asserts! (> (len vessel-ids) u0) ERR-INVALID-PARAMS)
    
    (map-set route-optimizations
      { optimization-id: optimization-id }
      {
        vessel-ids: vessel-ids,
        target-areas: target-areas,
        optimization-algorithm: "genetic-algorithm-v2",
        fuel-efficiency: u85, ;; Mock efficiency rating
        time-efficiency: u72,
        plastic-density-map: 0x1234, ;; Mock compressed data
        weather-constraints: (list "no-storms" "wind-under-25kts"),
        optimization-date: burn-block-height,
        implementation-status: "active"
      }
    )
    
    (ok optimization-id)
  )
)

(define-public (coordinate-collection-logistics (collection-id uint) (transport-method (string-ascii 100)) (processing-facility (string-ascii 200)))
  (let (
    (collection (unwrap! (map-get? plastic-collections { collection-id: collection-id }) ERR-NOT-FOUND))
    (logistics-id (+ collection-id u100000))
  )
    ;; Only vessel operator or contract owner can coordinate logistics
    (asserts! (or 
      (is-eq tx-sender (get operator-address (unwrap-panic (map-get? cleanup-vessels { vessel-id: (get vessel-id collection) }))))
      (is-eq tx-sender CONTRACT-OWNER)
    ) ERR-UNAUTHORIZED)
    
    (map-set collection-logistics
      { logistics-id: logistics-id }
      {
        collection-id: collection-id,
        pickup-vessel: (get vessel-id collection),
        transport-method: transport-method,
        processing-facility: processing-facility,
        delivery-schedule: (+ burn-block-height u1440), ;; 10 days from now
        transport-cost: u5000000, ;; Mock cost in micro-STX
        fuel-cost: u2000000,
        handling-requirements: (list "temperature-control" "contamination-prevention"),
        logistics-status: "scheduled",
        completion-date: u0
      }
    )
    
    (ok logistics-id)
  )
)

(define-public (update-vessel-location (vessel-id uint) (new-lat int) (new-lon int))
  (let (
    (vessel (unwrap! (map-get? cleanup-vessels { vessel-id: vessel-id }) ERR-NOT-FOUND))
  )
    (asserts! (is-eq tx-sender (get operator-address vessel)) ERR-UNAUTHORIZED)
    
    (map-set cleanup-vessels
      { vessel-id: vessel-id }
      (merge vessel {
        current-location: { lat: new-lat, lon: new-lon }
      })
    )
    
    (ok true)
  )
)

(define-public (complete-mission (mission-id uint))
  (let (
    (mission (unwrap! (map-get? cleanup-missions { mission-id: mission-id }) ERR-NOT-FOUND))
    (vessel (unwrap! (map-get? cleanup-vessels { vessel-id: (get vessel-id mission) }) ERR-NOT-FOUND))
  )
    (asserts! (is-eq tx-sender (get operator-address vessel)) ERR-UNAUTHORIZED)
    
    ;; Update mission status
    (map-set cleanup-missions
      { mission-id: mission-id }
      (merge mission {
        mission-status: "completed",
        end-date: burn-block-height
      })
    )
    
    ;; Update vessel mission count
    (map-set cleanup-vessels
      { vessel-id: (get vessel-id mission) }
      (merge vessel {
        missions-completed: (+ (get missions-completed vessel) u1)
      })
    )
    
    (ok true)
  )
)

;; Read-only functions
(define-read-only (get-cleanup-vessel (vessel-id uint))
  (map-get? cleanup-vessels { vessel-id: vessel-id })
)

(define-read-only (get-cleanup-mission (mission-id uint))
  (map-get? cleanup-missions { mission-id: mission-id })
)

(define-read-only (get-plastic-collection (collection-id uint))
  (map-get? plastic-collections { collection-id: collection-id })
)

(define-read-only (get-route-optimization (optimization-id uint))
  (map-get? route-optimizations { optimization-id: optimization-id })
)

(define-read-only (get-collection-logistics (logistics-id uint))
  (map-get? collection-logistics { logistics-id: logistics-id })
)

(define-read-only (get-vessel-performance (vessel-id uint) (period uint))
  (map-get? vessel-performance { vessel-id: vessel-id, period: period })
)

(define-read-only (get-processing-facility (facility-id (string-ascii 100)))
  (map-get? processing-facilities { facility-id: facility-id })
)

(define-read-only (get-platform-statistics)
  {
    total-vessels: (var-get next-vessel-id),
    total-missions: (var-get next-mission-id),
    total-plastic-collected: (var-get total-plastic-collected),
    total-fuel-equivalent: (var-get total-fuel-produced)
  }
)

(define-read-only (calculate-collection-value (plastic-weight uint))
  {
    fuel-equivalent-liters: (calculate-fuel-equivalent plastic-weight),
    environmental-impact-score: (* plastic-weight u10), ;; Mock scoring
    carbon-offset-kg: (/ plastic-weight u2) ;; 1kg plastic = 0.5kg CO2 offset
  }
)
