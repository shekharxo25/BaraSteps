#
# CocoaPods fallback only. The app builds this plugin through Swift Package
# Manager (ios/bara_health/Package.swift); CocoaPods trunk is read-only from
# 2 Dec 2026.
#
Pod::Spec.new do |s|
  s.name             = 'bara_health'
  s.version          = '0.1.0'
  s.summary          = 'BaraSteps in-house HealthKit plugin.'
  s.description      = 'Read-only HealthKit steps and distance, CMPedometer live walks, background delivery and the widget snapshot.'
  s.homepage         = 'https://barasteps.invalid'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'BaraSteps' => 'dev@barasteps.invalid' }
  s.source           = { :path => '.' }
  s.source_files     = 'bara_health/Sources/bara_health/**/*.swift'
  s.resource_bundles = { 'bara_health_privacy' => ['bara_health/Sources/bara_health/PrivacyInfo.xcprivacy'] }
  s.dependency 'Flutter'
  s.platform         = :ios, '17.0'
  s.frameworks       = 'HealthKit', 'CoreMotion', 'WidgetKit'
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES', 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386' }
  s.swift_version    = '5.9'
end
