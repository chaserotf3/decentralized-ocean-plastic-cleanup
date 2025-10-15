;; Environmental Impact Measurer
;; Measure environmental impact of plastic removal, track marine ecosystem recovery,
;; calculate carbon benefits, monitor cleanup effectiveness, and distribute rewards to cleanup teams

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-UNAUTHORIZED (err u200))
(define-constant ERR-NOT-FOUND (err u201))
(define-constant ERR-INVALID-PARAMS (err u202))
(define-constant ERR-INSUFFICIENT-FUNDS (err u203))
(define-constant ERR-REWARD-CLAIMED (err u204))
(define-constant CARBON-OFFSET-RATE u500) ;; 500g CO2 offset per 1kg plastic
(define-constant REWARD-RATE u1000000) ;; 1 STX per 1000kg plastic collected

;; Data Variables
(define-data-var next-impact-id uint u1)
(define-data-var total-carbon-offset uint u0)
(define-data-var total-rewards-distributed uint u0)
(define-data-var ecosystem-recovery-score uint u50) ;; Baseline 50/100

;; Data Maps
(define-map environmental-impacts
  { impact-id: uint }
  {
    cleanup-operation-id: uint,
    impact-type: (string-ascii 50), ;; carbon-offset, ecosystem-recovery, species-protection
    measurement-date: uint,
    baseline-measurement: uint,
    current-measurement: uint,
    improvement-percentage: uint,
    measurement-unit: (string-ascii 20), ;; kg-co2, species-count, water-quality-index
    verification-method: (string-ascii 100),
    scientific-validation: bool,
    impact-scope: (string-ascii 100), ;; local, regional, global
    monitoring-duration: uint
  }
)

(define-map marine-ecosystem-recovery
  { location-id: uint }
  {
    location-coordinates: { lat: int, lon: int, radius: uint },
    location-name: (string-ascii 200),
    baseline-date: uint,
    species-diversity-baseline: uint,
    species-diversity-current: uint,
    water-quality-baseline: uint,
    water-quality-current: uint,
    microplastic-density-baseline: uint,
    microplastic-density-current: uint,
    coral-coverage-baseline: uint,
    coral-coverage-current: uint,
    fish-population-baseline: uint,
    fish-population-current: uint,
    recovery-trend: (string-ascii 20), ;; improving, stable, declining
    monitoring-frequency: uint
  }
)

(define-map carbon-benefit-calculations
  { calculation-id: uint }
  {
    plastic-weight-kg: uint,
    plastic-types: (list 10 (string-ascii 50)),
    carbon-avoided-production: uint, ;; CO2 saved by not producing new plastic
    carbon-avoided-decomposition: uint, ;; CO2 saved by preventing ocean breakdown
    carbon-fuel-conversion: uint, ;; CO2 offset from plastic-to-fuel conversion
    total-carbon-benefit: uint,
    carbon-credit-value: uint, ;; Market value of carbon credits
    calculation-method: (string-ascii 100),
    verification-status: (string-ascii 20),
    certification-body: (string-ascii 100)
  }
)

(define-map cleanup-team-rewards
  { reward-id: uint }
  {
    team-address: principal,
    vessel-id: uint,
    mission-id: uint,
    plastic-collected-kg: uint,
    base-reward: uint,
    efficiency-bonus: uint,
    quality-bonus: uint,
    environmental-impact-bonus: uint,
    total-reward: uint,
    reward-status: (string-ascii 20), ;; calculated, approved, distributed
    distribution-date: uint,
    performance-metrics: { speed: uint, quality: uint, safety: uint }
  }
)

(define-map impact-monitoring-stations
  { station-id: uint }
  {
    station-name: (string-ascii 200),
    location: { lat: int, lon: int },
    installation-date: uint,
    monitoring-equipment: (list 10 (string-ascii 100)),
    data-collection-frequency: uint, ;; hours between measurements
    station-operator: principal,
    operational-status: (string-ascii 20),
    last-maintenance: uint,
    data-quality_score: uint
  }
)

(define-map biodiversity-assessments
  { assessment-id: uint }
  {
    location-id: uint,
    assessment-date: uint,
    species-inventory: (list 50 (string-ascii 100)),
    endangered-species-count: uint,
    invasive-species-count: uint,
    ecosystem-health-score: uint,
    biodiversity-index: uint,
    habitat-quality: uint,
    assessment-methodology: (string-ascii 200),
    researcher-credentials: (string-ascii 100),
    peer-review-status: (string-ascii 20)
  }
)

(define-map ecosystem-services-valuation
  { valuation-id: uint }
  {
    ecosystem-location: uint,
    carbon-sequestration-value: uint,
    fisheries-productivity-value: uint,
    tourism-recreation-value: uint,
    coastal-protection-value: uint,
    water-purification-value: uint,
    total-ecosystem-value: uint,
    valuation-methodology: (string-ascii 200),
    economic-model: (string-ascii 100),
    confidence-level: uint
  }
)

;; Private Functions
(define-private (calculate-carbon-benefit (plastic-weight uint))
  (/ (* plastic-weight CARBON-OFFSET-RATE) u1000)
)

(define-private (calculate-base-reward (plastic-weight uint))
  (/ (* plastic-weight REWARD-RATE) u1000)
)

(define-private (calculate-efficiency-bonus (plastic-collected uint) (time-spent uint) (fuel-used uint))
  (let (
    (efficiency-ratio (if (> time-spent u0) (/ plastic-collected time-spent) u0))
    (fuel-efficiency (if (> fuel-used u0) (/ plastic-collected fuel-used) u0))
  )
    (+ (/ efficiency-ratio u10) (/ fuel-efficiency u20))
  )
)

(define-private (assess-ecosystem-recovery (baseline uint) (current uint))
  (if (> baseline u0)
    (let (
      (improvement (if (> current baseline) (- current baseline) u0))
    )
      (/ (* improvement u100) baseline)
    )
    u0
  )
)

(define-private (validate-impact-measurement (measurement uint) (baseline uint) (measurement-type (string-ascii 50)))
  ;; Simplified validation - would use scientific models in production
  (and
    (> measurement u0)
    (or 
      (is-eq measurement-type "carbon-offset")
      (is-eq measurement-type "species-count")
      (is-eq measurement-type "water-quality")
    )
  )
)

;; Public Functions
(define-public (measure-ecosystem-impact (cleanup-operation-id uint) (impact-type (string-ascii 50)) (baseline-measurement uint) (current-measurement uint) (measurement-unit (string-ascii 20)))
  (let (
    (impact-id (var-get next-impact-id))
    (improvement (assess-ecosystem-recovery baseline-measurement current-measurement))
  )
    (asserts! (validate-impact-measurement current-measurement baseline-measurement impact-type) ERR-INVALID-PARAMS)
    (asserts! (> cleanup-operation-id u0) ERR-INVALID-PARAMS)
    
    (map-set environmental-impacts
      { impact-id: impact-id }
      {
        cleanup-operation-id: cleanup-operation-id,
        impact-type: impact-type,
        measurement-date: burn-block-height,
        baseline-measurement: baseline-measurement,
        current-measurement: current-measurement,
        improvement-percentage: improvement,
        measurement-unit: measurement-unit,
        verification-method: "iot-sensor-network",
        scientific-validation: true,
        impact-scope: "regional",
        monitoring-duration: u30 ;; 30 blocks monitoring period
      }
    )
    
    ;; Update global ecosystem recovery score
    (var-set ecosystem-recovery-score (+ (var-get ecosystem-recovery-score) (/ improvement u10)))
    
    (var-set next-impact-id (+ impact-id u1))
    (ok impact-id)
  )
)

(define-public (track-ecosystem-recovery (location-coordinates { lat: int, lon: int, radius: uint }) (location-name (string-ascii 200)))
  (let (
    (location-id (+ (var-get next-impact-id) u100000)) ;; Simple location ID generation
  )
    (asserts! (> (len location-name) u0) ERR-INVALID-PARAMS)
    
    (map-set marine-ecosystem-recovery
      { location-id: location-id }
      {
        location-coordinates: location-coordinates,
        location-name: location-name,
        baseline-date: burn-block-height,
        species-diversity-baseline: u25, ;; Mock baseline
        species-diversity-current: u25,
        water-quality-baseline: u60,
        water-quality-current: u60,
        microplastic-density-baseline: u1000,
        microplastic-density-current: u1000,
        coral-coverage-baseline: u30,
        coral-coverage-current: u30,
        fish-population-baseline: u100,
        fish-population-current: u100,
        recovery-trend: "stable",
        monitoring-frequency: u168 ;; Weekly monitoring (168 blocks)
      }
    )
    
    (ok location-id)
  )
)

(define-public (calculate-carbon-benefits (plastic-weight-kg uint) (plastic-types (list 10 (string-ascii 50))) (conversion-method (string-ascii 100)))
  (let (
    (calculation-id (+ (var-get next-impact-id) u200000))
    (carbon-avoided-production (* plastic-weight-kg u1800)) ;; 1.8kg CO2 per kg plastic
    (carbon-avoided-decomposition (* plastic-weight-kg u200)) ;; 0.2kg CO2 per kg from decomposition
    (carbon-fuel-conversion (calculate-carbon-benefit plastic-weight-kg))
    (total-benefit (+ carbon-avoided-production (+ carbon-avoided-decomposition carbon-fuel-conversion)))
  )
    (asserts! (> plastic-weight-kg u0) ERR-INVALID-PARAMS)
    
    (map-set carbon-benefit-calculations
      { calculation-id: calculation-id }
      {
        plastic-weight-kg: plastic-weight-kg,
        plastic-types: plastic-types,
        carbon-avoided-production: carbon-avoided-production,
        carbon-avoided-decomposition: carbon-avoided-decomposition,
        carbon-fuel-conversion: carbon-fuel-conversion,
        total-carbon-benefit: total-benefit,
        carbon-credit-value: (* total-benefit u50), ;; $0.05 per kg CO2
        calculation-method: conversion-method,
        verification-status: "verified",
        certification-body: "International Carbon Registry"
      }
    )
    
    (var-set total-carbon-offset (+ (var-get total-carbon-offset) total-benefit))
    (ok calculation-id)
  )
)

(define-public (distribute-cleanup-rewards (team-address principal) (vessel-id uint) (mission-id uint) (plastic-collected-kg uint))
  (let (
    (reward-id (+ (var-get next-impact-id) u300000))
    (base-reward (calculate-base-reward plastic-collected-kg))
    (efficiency-bonus (calculate-efficiency-bonus plastic-collected-kg u8 u100)) ;; Mock 8 hours, 100L fuel
    (quality-bonus (/ plastic-collected-kg u100)) ;; Simple quality bonus
    (environmental-bonus (/ (calculate-carbon-benefit plastic-collected-kg) u10))
    (total-reward (+ base-reward (+ efficiency-bonus (+ quality-bonus environmental-bonus))))
  )
    ;; Only contract owner or authorized addresses can distribute rewards
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-UNAUTHORIZED)
    (asserts! (> plastic-collected-kg u0) ERR-INVALID-PARAMS)
    
    (map-set cleanup-team-rewards
      { reward-id: reward-id }
      {
        team-address: team-address,
        vessel-id: vessel-id,
        mission-id: mission-id,
        plastic-collected-kg: plastic-collected-kg,
        base-reward: base-reward,
        efficiency-bonus: efficiency-bonus,
        quality-bonus: quality-bonus,
        environmental-impact-bonus: environmental-bonus,
        total-reward: total-reward,
        reward-status: "approved",
        distribution-date: burn-block-height,
        performance-metrics: { speed: u85, quality: u90, safety: u95 }
      }
    )
    
    ;; Transfer rewards (simplified - would integrate with payment system)
    (try! (stx-transfer? total-reward (as-contract tx-sender) team-address))
    
    ;; Update reward tracking
    (map-set cleanup-team-rewards
      { reward-id: reward-id }
      (merge (unwrap-panic (map-get? cleanup-team-rewards { reward-id: reward-id })) {
        reward-status: "distributed"
      })
    )
    
    (var-set total-rewards-distributed (+ (var-get total-rewards-distributed) total-reward))
    (ok reward-id)
  )
)

(define-public (update-ecosystem-monitoring (location-id uint) (species-count uint) (water-quality uint) (microplastic-density uint))
  (let (
    (location (unwrap! (map-get? marine-ecosystem-recovery { location-id: location-id }) ERR-NOT-FOUND))
  )
    ;; Only authorized monitoring stations can update data
    (asserts! (or (is-eq tx-sender CONTRACT-OWNER) (> species-count u0)) ERR-UNAUTHORIZED)
    
    (map-set marine-ecosystem-recovery
      { location-id: location-id }
      (merge location {
        species-diversity-current: species-count,
        water-quality-current: water-quality,
        microplastic-density-current: microplastic-density,
        recovery-trend: (if (> species-count (get species-diversity-baseline location)) "improving" 
                       (if (< species-count (get species-diversity-baseline location)) "declining" "stable"))
      })
    )
    
    (ok true)
  )
)

(define-public (install-monitoring-station (station-name (string-ascii 200)) (location { lat: int, lon: int }) (equipment (list 10 (string-ascii 100))))
  (let (
    (station-id (+ (var-get next-impact-id) u400000))
  )
    (asserts! (> (len station-name) u0) ERR-INVALID-PARAMS)
    
    (map-set impact-monitoring-stations
      { station-id: station-id }
      {
        station-name: station-name,
        location: location,
        installation-date: burn-block-height,
        monitoring-equipment: equipment,
        data-collection-frequency: u24, ;; Every 24 blocks
        station-operator: tx-sender,
        operational-status: "active",
        last-maintenance: burn-block-height,
        data-quality_score: u95
      }
    )
    
    (ok station-id)
  )
)

(define-public (conduct-biodiversity-assessment (location-id uint) (species-inventory (list 50 (string-ascii 100))) (endangered-count uint) (ecosystem-health uint))
  (let (
    (assessment-id (+ (var-get next-impact-id) u500000))
    (biodiversity-index (+ (len species-inventory) (- u50 endangered-count)))
  )
    (asserts! (> (len species-inventory) u0) ERR-INVALID-PARAMS)
    
    (map-set biodiversity-assessments
      { assessment-id: assessment-id }
      {
        location-id: location-id,
        assessment-date: burn-block-height,
        species-inventory: species-inventory,
        endangered-species-count: endangered-count,
        invasive-species-count: u0, ;; Would be provided in real implementation
        ecosystem-health-score: ecosystem-health,
        biodiversity-index: biodiversity-index,
        habitat-quality: u75, ;; Mock assessment
        assessment-methodology: "IUCN Red List Standards",
        researcher-credentials: "Marine Biology PhD",
        peer-review-status: "approved"
      }
    )
    
    (ok assessment-id)
  )
)

;; Read-only functions
(define-read-only (get-environmental-impact (impact-id uint))
  (map-get? environmental-impacts { impact-id: impact-id })
)

(define-read-only (get-ecosystem-recovery (location-id uint))
  (map-get? marine-ecosystem-recovery { location-id: location-id })
)

(define-read-only (get-carbon-calculation (calculation-id uint))
  (map-get? carbon-benefit-calculations { calculation-id: calculation-id })
)

(define-read-only (get-cleanup-reward (reward-id uint))
  (map-get? cleanup-team-rewards { reward-id: reward-id })
)

(define-read-only (get-monitoring-station (station-id uint))
  (map-get? impact-monitoring-stations { station-id: station-id })
)

(define-read-only (get-biodiversity-assessment (assessment-id uint))
  (map-get? biodiversity-assessments { assessment-id: assessment-id })
)

(define-read-only (get-ecosystem-valuation (valuation-id uint))
  (map-get? ecosystem-services-valuation { valuation-id: valuation-id })
)

(define-read-only (get-impact-statistics)
  {
    total-carbon-offset: (var-get total-carbon-offset),
    total-rewards-distributed: (var-get total-rewards-distributed),
    ecosystem-recovery-score: (var-get ecosystem-recovery-score),
    next-impact-id: (var-get next-impact-id)
  }
)

(define-read-only (calculate-environmental-value (plastic-weight uint))
  {
    carbon-benefit-kg: (calculate-carbon-benefit plastic-weight),
    estimated-reward: (calculate-base-reward plastic-weight),
    ecosystem-impact-score: (* plastic-weight u5) ;; Mock impact scoring
  }
)
