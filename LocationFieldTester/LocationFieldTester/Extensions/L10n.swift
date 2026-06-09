import Foundation

/// Centralized localized UI strings (en / zh-Hans).
enum L10n {
    // MARK: - Tabs
    static var tabLiveLocation: String { loc("tab.live_location") }
    static var tabSourceRisk: String { loc("tab.source_risk") }
    static var tabHeading: String { loc("tab.heading") }
    static var tabHistory: String { loc("tab.history") }
    static var tabMore: String { loc("tab.more") }

    // MARK: - Common
    static var invalid: String { loc("common.invalid") }
    static var none: String { loc("common.none") }
    static var version: String { loc("common.version") }
    static var settings: String { loc("common.settings") }
    static var exportAll: String { loc("common.export_all") }
    static var shareJSON: String { loc("common.share_json") }
    static var copyLatestJSON: String { loc("common.copy_latest_json") }
    static var startLocation: String { loc("common.start_location") }
    static var stopLocation: String { loc("common.stop_location") }
    static var singleFix: String { loc("common.single_fix") }
    static var simulatedBadge: String { loc("common.badge_simulated") }
    static var accessoryBadge: String { loc("common.badge_accessory") }
    static var entered: String { loc("common.entered") }
    static var exited: String { loc("common.exited") }

    // MARK: - Dashboard
    static var navLiveLocation: String { loc("dashboard.title") }
    static var systemLocationDisabled: String { loc("dashboard.system_disabled") }
    static var sectionPermission: String { loc("dashboard.section.permission") }
    static var sectionCoordinates: String { loc("dashboard.section.coordinates") }
    static var sectionAltitudeMotion: String { loc("dashboard.section.altitude_motion") }
    static var sectionTimestamp: String { loc("dashboard.section.timestamp") }
    static var sectionManagerConfig: String { loc("dashboard.section.manager_config") }
    static var sectionLiveUpdates: String { loc("dashboard.section.live_updates") }
    static var waitingForLocation: String { loc("dashboard.waiting_location") }
    static var noteReducedAccuracy: String { loc("dashboard.note.reduced_accuracy") }
    static var noteCourseVsHeading: String { loc("dashboard.note.course_vs_heading") }
    static var requestTemporaryAccuracy: String { loc("dashboard.request_temporary_accuracy") }
    static var noLiveUpdateData: String { loc("dashboard.no_live_update") }

    // MARK: - Source banner
    static var bannerSimulated: String { loc("banner.simulated") }
    static var bannerAccessory: String { loc("banner.accessory") }
    static var bannerUnknown: String { loc("banner.unknown") }
    static var bannerUnmarked: String { loc("banner.unmarked") }
    static var bannerDisclaimer: String { loc("banner.disclaimer") }
    static var sourceInfoNil: String { loc("banner.source_nil") }

    // MARK: - Risk levels
    static var riskSimulated: String { loc("risk.simulated") }
    static var riskAccessory: String { loc("risk.accessory") }
    static var riskUnmarked: String { loc("risk.unmarked") }
    static var riskUnknown: String { loc("risk.unknown") }

    // MARK: - Source & risk screen
    static var navSourceRisk: String { loc("source.title") }
    static var sectionSourceInfo: String { loc("source.section.info") }
    static var sectionInterpretation: String { loc("source.section.interpretation") }
    static var sectionWrongConclusion: String { loc("source.section.wrong") }
    static var sectionEvaluation: String { loc("source.section.evaluation") }
    static var noteSimulatedXcode: String { loc("source.note.simulated_xcode") }
    static var noteAccessory: String { loc("source.note.accessory") }
    static var noteNilSource: String { loc("source.note.nil_source") }
    static var meaningSimulated: String { loc("source.meaning.simulated") }
    static var meaningAccessory: String { loc("source.meaning.accessory") }
    static var meaningNil: String { loc("source.meaning.nil") }
    static var meaningUnmarked: String { loc("source.meaning.unmarked") }
    static var wrongConclusion: String { loc("source.wrong_conclusion") }
    static var evalSourceMark: String { loc("source.eval.source") }
    static var evalAccuracy: String { loc("source.eval.accuracy") }
    static var evalMotion: String { loc("source.eval.motion") }
    static var evalTimestamp: String { loc("source.eval.timestamp") }
    static var evalAuthAccuracy: String { loc("source.eval.auth_accuracy") }
    static var evalAccessory: String { loc("source.eval.accessory") }
    static var evalTrajectory: String { loc("source.eval.trajectory") }
    static var evalEnvironment: String { loc("source.eval.environment") }

    // MARK: - Heading
    static var navHeading: String { loc("heading.title") }
    static var headingExplainer: String { loc("heading.explainer") }
    static var waitingHeading: String { loc("heading.waiting") }
    static var headingUnavailable: String { loc("heading.unavailable") }
    static var compareCourse: String { loc("heading.compare_course") }
    static var noteMagneticNorth: String { loc("heading.note.magnetic") }
    static var noteTrueNorth: String { loc("heading.note.true_north") }

    // MARK: - History
    static var navHistory: String { loc("history.title") }
    static var historyEmpty: String { loc("history.empty") }
    static func historyEmptyDescription(_ limit: Int) -> String {
        String(format: loc("history.empty_description"), limit)
    }
    static var navSnapshotDetail: String { loc("history.detail_title") }
    static var sectionCoordinatesShort: String { loc("history.section.coordinates") }
    static var sectionSourcePermissionTime: String { loc("history.section.source_permission") }
    static var sectionDescriptionDebug: String { loc("history.section.description") }

    // MARK: - More
    static var navMore: String { loc("more.title") }
    static var sectionMonitoring: String { loc("more.section.monitoring") }
    static var sectionGeocoding: String { loc("more.section.geocoding") }
    static var sectionSystem: String { loc("more.section.system") }
    static var linkVisit: String { loc("more.link.visit") }
    static var linkGeofence: String { loc("more.link.geofence") }
    static var linkPlacemark: String { loc("more.link.placemark") }
    static var linkCapabilities: String { loc("more.link.capabilities") }
    static var linkGNSS: String { loc("more.link.gnss") }

    // MARK: - Settings
    static var navSettings: String { loc("settings.title") }
    static var sectionTestScenario: String { loc("settings.section.scenario") }
    static var scenarioUnset: String { loc("settings.scenario.unset") }
    static var scenarioRealOutdoor: String { loc("settings.scenario.real_outdoor") }
    static var scenarioXcode: String { loc("settings.scenario.xcode") }
    static var scenarioGPX: String { loc("settings.scenario.gpx") }
    static var scenarioReduced: String { loc("settings.scenario.reduced") }
    static var scenarioDenied: String { loc("settings.scenario.denied") }
    static var scenarioAccessory: String { loc("settings.scenario.accessory") }
    static var scenarioHint: String { loc("settings.scenario.hint") }
    static var sectionAbout: String { loc("settings.section.about") }
    static var historyLimit: String { loc("settings.history_limit") }
    static var sectionSimulateHint: String { loc("settings.section.simulate_hint") }
    static var simulateHint: String { loc("settings.simulate_hint") }

    // MARK: - Geofence
    static var navGeofence: String { loc("geofence.title") }
    static var sectionActions: String { loc("geofence.section.actions") }
    static func geofenceRadius(_ meters: Int) -> String {
        String(format: loc("geofence.radius"), meters)
    }
    static var createGeofence: String { loc("geofence.create") }
    static var clearGeofences: String { loc("geofence.clear") }
    static var sectionMonitored: String { loc("geofence.section.monitored") }
    static var sectionEvents: String { loc("geofence.section.events") }
    static var noEvents: String { loc("geofence.no_events") }
    static func geofenceCenter(_ lat: Double, _ lon: Double) -> String {
        String(format: loc("geofence.center"), lat, lon)
    }
    static func geofenceRadiusLabel(_ meters: Int) -> String {
        String(format: loc("geofence.radius_label"), meters)
    }

    // MARK: - Placemark
    static var navPlacemark: String { loc("placemark.title") }
    static var geocoding: String { loc("placemark.geocoding") }
    static var reverseGeocode: String { loc("placemark.reverse_geocode") }
    static var placemarkEmpty: String { loc("placemark.empty") }

    // MARK: - Capabilities
    static var navCapabilities: String { loc("capabilities.title") }
    static var sectionCapabilities: String { loc("capabilities.section") }

    // MARK: - GNSS
    static var navGNSS: String { loc("gnss.title") }
    static var gnssIntro: String { loc("gnss.intro") }
    static var sectionUnavailableFields: String { loc("gnss.section.fields") }
    static var gnssField0: String { loc("gnss.field.0") }
    static var gnssField1: String { loc("gnss.field.1") }
    static var gnssField2: String { loc("gnss.field.2") }
    static var gnssField3: String { loc("gnss.field.3") }
    static var gnssField4: String { loc("gnss.field.4") }
    static var gnssField5: String { loc("gnss.field.5") }
    static var gnssField6: String { loc("gnss.field.6") }
    static var gnssField7: String { loc("gnss.field.7") }
    static var gnssField8: String { loc("gnss.field.8") }
    static var gnssField9: String { loc("gnss.field.9") }
    static var gnssField10: String { loc("gnss.field.10") }
    static var gnssField11: String { loc("gnss.field.11") }
    static var gnssField12: String { loc("gnss.field.12") }
    static var gnssField13: String { loc("gnss.field.13") }
    static var gnssFields: [String] {
        [gnssField0, gnssField1, gnssField2, gnssField3, gnssField4, gnssField5, gnssField6,
         gnssField7, gnssField8, gnssField9, gnssField10, gnssField11, gnssField12, gnssField13]
    }

    // MARK: - Visit
    static var navVisit: String { loc("visit.title") }
    static var visitEmpty: String { loc("visit.empty") }
    static var visitEmptyDescription: String { loc("visit.empty_description") }

    // MARK: - Authorization display
    static var authNotDetermined: String { loc("auth.not_determined") }
    static var authRestricted: String { loc("auth.restricted") }
    static var authDenied: String { loc("auth.denied") }
    static var authAlways: String { loc("auth.always") }
    static var authWhenInUse: String { loc("auth.when_in_use") }
    static func authUnknown(_ raw: Int32) -> String {
        String(format: loc("auth.unknown"), raw)
    }
    static var accuracyFull: String { loc("auth.accuracy_full") }
    static var accuracyReduced: String { loc("auth.accuracy_reduced") }

    // MARK: - Errors
    static var geocoderRateLimit: String { loc("error.geocoder_rate_limit") }
    static var geocoderNoResult: String { loc("error.geocoder_no_result") }
    static var geofenceMonitoringUnavailable: String { loc("error.geofence_monitoring") }
    static var geofenceInvalidRadius: String { loc("error.geofence_radius") }
    static var geofenceNoLocation: String { loc("error.geofence_no_location") }

    // MARK: - Banner formatted
    static func bannerSimulatedSoftware(_ value: Bool) -> String {
        String(format: loc("banner.fmt.simulated"), value.description)
    }
    static func bannerProducedAccessory(_ value: Bool) -> String {
        String(format: loc("banner.fmt.accessory"), value.description)
    }
    static func bannerRiskLevel(_ level: String) -> String {
        String(format: loc("banner.fmt.risk"), level)
    }

    private static func loc(_ key: String.LocalizationValue) -> String {
        String(localized: key)
    }
}
