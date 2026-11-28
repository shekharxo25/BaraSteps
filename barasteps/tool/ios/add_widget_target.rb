#!/usr/bin/env ruby
# frozen_string_literal: true

# Wires the BaraWidgets extension and the dev/stg/prod flavors into
# app/ios/Runner.xcodeproj. Run on a Mac, from the repo root, once after
# checkout (it is idempotent, so re-running is safe):
#
#   gem install xcodeproj -v '>= 1.27'   # needs XCLocalSwiftPackageReference
#   ruby tool/ios/add_widget_target.rb
#
# What it does
#   1. Flavors: Debug/Release/Profile x dev/stg/prod build configurations on
#      the project and every target, based on app/ios/Flutter/<Config>-<flavor>.xcconfig;
#      shared schemes "dev", "stg", "prod" (what `flutter run --flavor dev` uses).
#   2. Runner: bundle id $(BARA_BUNDLE_ID), Runner.entitlements, iOS 17, iPhone only,
#      PrivacyInfo.xcprivacy, BaraWalkChannel.swift and the shared intent files.
#   3. BaraWidgets: a WidgetKit app extension (iOS 17) with every Swift file under
#      app/ios/BaraWidgets, its asset catalog, Info.plist, entitlements and
#      PrivacyInfo.xcprivacy; bundle id $(BARA_BUNDLE_ID).widgets.
#   4. Links the local Swift package packages/bara_widget_core_swift
#      (product BaraWidgetCore) to both targets.
#   5. Embeds the extension in Runner ("Embed Foundation Extensions", PlugIns)
#      and moves that phase above Flutter's "Run Script" phase, which avoids
#      Xcode's "Cycle inside Runner" build error.

require 'pathname'
require 'xcodeproj'

ROOT = File.expand_path('../..', __dir__)
IOS = File.join(ROOT, 'app', 'ios')
PROJECT_PATH = File.join(IOS, 'Runner.xcodeproj')
WIDGET_DIR = File.join(IOS, 'BaraWidgets')
SHARED_DIR = File.join(WIDGET_DIR, 'Shared')
PACKAGE_PATH = '../../packages/bara_widget_core_swift' # relative to app/ios
PACKAGE_PRODUCT = 'BaraWidgetCore'
EXT_NAME = 'BaraWidgets'
FLAVORS = %w[dev stg prod].freeze
BASES = { 'Debug' => :debug, 'Release' => :release, 'Profile' => :release }.freeze
DEPLOYMENT_TARGET = '17.0'

unless defined?(Xcodeproj::Project::Object::XCLocalSwiftPackageReference)
  abort 'xcodeproj is too old (no XCLocalSwiftPackageReference). Run: gem install xcodeproj'
end

project = Xcodeproj::Project.open(PROJECT_PATH)
runner = project.targets.find { |t| t.name == 'Runner' } or abort 'Runner target not found'

# ---------------------------------------------------------------------------
# Helpers

def find_group(parent, path)
  parent.children.find { |c| c.isa == 'PBXGroup' && (c.path == path || c.name == path) }
end

def ensure_group(parent, path)
  find_group(parent, path) || parent.new_group(path, path)
end

# File reference for an absolute path, creating nested groups that mirror the
# folders below `root_dir`.
def ensure_file(root_group, root_dir, abs_path)
  rel = Pathname(abs_path).relative_path_from(Pathname(root_dir)).to_s
  parts = rel.split('/')
  group = root_group
  parts[0..-2].each { |p| group = ensure_group(group, p) }
  group.files.find { |f| f.path == parts.last } || group.new_reference(parts.last)
end

def xcconfig_ref(project, name)
  flutter = project.main_group.children.find { |c| c.isa == 'PBXGroup' && c.display_name == 'Flutter' } ||
            project.main_group.new_group('Flutter')
  path = "Flutter/#{name}"
  flutter.files.find { |f| f.path == path || f.path == name } ||
    flutter.new_reference(File.join(IOS, 'Flutter', name))
end

def clone_config(list, base_name, new_name)
  existing = list.build_configurations.find { |c| c.name == new_name }
  return existing if existing

  base = list.build_configurations.find { |c| c.name == base_name } or abort "missing #{base_name}"
  cfg = list.project.new(Xcodeproj::Project::Object::XCBuildConfiguration)
  cfg.name = new_name
  cfg.build_settings = Marshal.load(Marshal.dump(base.build_settings))
  cfg.base_configuration_reference = base.base_configuration_reference
  list.build_configurations << cfg
  cfg
end

# Every configuration name and the xcconfig it builds on.
def all_configs
  plain = { 'Debug' => 'Debug.xcconfig', 'Release' => 'Release.xcconfig', 'Profile' => 'Release.xcconfig' }
  flavored = BASES.keys.product(FLAVORS).to_h { |b, f| ["#{b}-#{f}", "#{b}-#{f}.xcconfig"] }
  plain.merge(flavored)
end

def base_of(config_name)
  config_name.split('-').first
end

def link_package(project, target, package)
  return if target.package_product_dependencies.any? { |d| d.product_name == PACKAGE_PRODUCT }

  dep = project.new(Xcodeproj::Project::Object::XCSwiftPackageProductDependency)
  dep.package = package
  dep.product_name = PACKAGE_PRODUCT
  target.package_product_dependencies << dep
  build_file = project.new(Xcodeproj::Project::Object::PBXBuildFile)
  build_file.product_ref = dep
  target.frameworks_build_phase.files << build_file
end

def add_sources(target, refs)
  have = target.source_build_phase.files_references
  target.add_file_references(refs.reject { |r| have.include?(r) })
end

def add_resources(target, refs)
  have = target.resources_build_phase.files_references
  target.add_resources(refs.reject { |r| have.include?(r) })
end

# ---------------------------------------------------------------------------
# 1. Flavor configurations (project + existing targets)

all_configs.each_key do |name|
  next unless name.include?('-')

  clone_config(project.build_configuration_list, base_of(name), name)
  project.targets.each { |t| clone_config(t.build_configuration_list, base_of(name), name) }
end
project.build_configuration_list.build_configurations.each do |c|
  c.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = DEPLOYMENT_TARGET
end

# ---------------------------------------------------------------------------
# 2. Runner

runner.build_configuration_list.build_configurations.each do |c|
  xc = all_configs[c.name]
  c.base_configuration_reference = xcconfig_ref(project, xc) if xc
  s = c.build_settings
  s['PRODUCT_BUNDLE_IDENTIFIER'] = '$(BARA_BUNDLE_ID)'
  s['CODE_SIGN_ENTITLEMENTS'] = 'Runner/Runner.entitlements'
  s['IPHONEOS_DEPLOYMENT_TARGET'] = DEPLOYMENT_TARGET
  s['TARGETED_DEVICE_FAMILY'] = '1'
end
runner_group = find_group(project.main_group, 'Runner') or abort 'Runner group not found'
runner_dir = File.join(IOS, 'Runner')
add_sources(runner, %w[BaraWalkChannel.swift ActivityUpdate.swift].map { |f| ensure_file(runner_group, runner_dir, File.join(runner_dir, f)) })
add_resources(runner, [ensure_file(runner_group, runner_dir, File.join(runner_dir, 'PrivacyInfo.xcprivacy'))])
ensure_file(runner_group, runner_dir, File.join(runner_dir, 'Runner.entitlements'))

# ---------------------------------------------------------------------------
# 3. BaraWidgets extension target

ext = project.targets.find { |t| t.name == EXT_NAME } ||
      project.new_target(:app_extension, EXT_NAME, :ios, DEPLOYMENT_TARGET, nil, :swift)
all_configs.each_key do |name|
  next if ext.build_configuration_list.build_configurations.any? { |c| c.name == name }

  template = ext.build_configuration_list.build_configurations.find { |c| c.name == base_of(name) } ||
             ext.build_configuration_list.build_configurations.find { |c| c.type == BASES[base_of(name)] } ||
             ext.build_configuration_list.build_configurations.first
  clone_config(ext.build_configuration_list, template.name, name)
end
ext.build_configuration_list.build_configurations.each do |c|
  c.base_configuration_reference = xcconfig_ref(project, all_configs.fetch(c.name, 'Release.xcconfig'))
  s = c.build_settings
  s['PRODUCT_NAME'] = '$(TARGET_NAME)'
  s['PRODUCT_BUNDLE_IDENTIFIER'] = '$(BARA_BUNDLE_ID).widgets'
  s['INFOPLIST_FILE'] = 'BaraWidgets/Info.plist'
  s['GENERATE_INFOPLIST_FILE'] = 'NO'
  s['CODE_SIGN_ENTITLEMENTS'] = 'BaraWidgets/BaraWidgets.entitlements'
  s['CODE_SIGN_STYLE'] = 'Automatic'
  s['IPHONEOS_DEPLOYMENT_TARGET'] = DEPLOYMENT_TARGET
  s['TARGETED_DEVICE_FAMILY'] = '1'
  s['SWIFT_VERSION'] = '6.0'
  s['ASSETCATALOG_COMPILER_GENERATE_SWIFT_ASSET_SYMBOL_EXTENSIONS'] = 'YES'
  s['SKIP_INSTALL'] = 'YES'
  s['APPLICATION_EXTENSION_API_ONLY'] = 'YES'
  s['ASSETCATALOG_COMPILER_GLOBAL_ACCENT_COLOR_NAME'] = 'AccentColor'
  s['ASSETCATALOG_COMPILER_WIDGET_BACKGROUND_COLOR_NAME'] = 'WidgetBackground'
  s['LD_RUNPATH_SEARCH_PATHS'] = ['$(inherited)', '@executable_path/Frameworks', '@executable_path/../../Frameworks']
  s['SWIFT_EMIT_LOC_STRINGS'] = 'YES'
  s.delete('SWIFT_OBJC_BRIDGING_HEADER')
end

widget_group = ensure_group(project.main_group, 'BaraWidgets')
swift_files = Dir.glob(File.join(WIDGET_DIR, '**', '*.swift')).sort
widget_refs = swift_files.map { |f| ensure_file(widget_group, WIDGET_DIR, f) }
add_sources(ext, widget_refs)
add_resources(ext, [
  ensure_file(widget_group, WIDGET_DIR, File.join(WIDGET_DIR, 'Assets.xcassets')),
  ensure_file(widget_group, WIDGET_DIR, File.join(WIDGET_DIR, 'PrivacyInfo.xcprivacy'))
])
%w[Info.plist BaraWidgets.entitlements README.md].each do |f|
  ensure_file(widget_group, WIDGET_DIR, File.join(WIDGET_DIR, f))
end

# Intents and the command bridge run in the app's process too.
shared_refs = Dir.glob(File.join(SHARED_DIR, '*.swift')).sort.map { |f| ensure_file(widget_group, WIDGET_DIR, f) }
add_sources(runner, shared_refs)

# ---------------------------------------------------------------------------
# 4. Local Swift package -> both targets

package = project.root_object.package_references.find do |r|
  r.isa == 'XCLocalSwiftPackageReference' && r.relative_path == PACKAGE_PATH
end
unless package
  package = project.new(Xcodeproj::Project::Object::XCLocalSwiftPackageReference)
  package.relative_path = PACKAGE_PATH
  project.root_object.package_references << package
end
link_package(project, ext, package)
link_package(project, runner, package)

# ---------------------------------------------------------------------------
# 5. Embed the extension; put the embed phase above Flutter's "Run Script"

embed = runner.copy_files_build_phases.find { |p| p.name == 'Embed Foundation Extensions' } ||
        runner.new_copy_files_build_phase('Embed Foundation Extensions')
embed.symbol_dst_subfolder_spec = :plug_ins
embed.dst_path = ''
unless embed.files_references.include?(ext.product_reference)
  build_file = embed.add_file_reference(ext.product_reference, true)
  build_file.settings = { 'ATTRIBUTES' => ['RemoveHeadersOnCopy'] }
end
runner.add_dependency(ext) unless runner.dependencies.any? { |d| d.target == ext }

phases = runner.build_phases
phases.delete(embed)
anchor = phases.index { |p| p.display_name == 'Run Script' } ||
         phases.index { |p| p.display_name == 'Thin Binary' } ||
         phases.length
phases.insert(anchor, embed)

# ---------------------------------------------------------------------------
# Schemes: dev / stg / prod (Flutter flavors look for a scheme named like the flavor)

FLAVORS.each do |f|
  scheme = Xcodeproj::XCScheme.new
  scheme.add_build_target(runner)
  scheme.set_launch_target(runner)
  scheme.launch_action.build_configuration = "Debug-#{f}"
  scheme.test_action.build_configuration = "Debug-#{f}"
  scheme.analyze_action.build_configuration = "Debug-#{f}"
  scheme.profile_action.build_configuration = "Profile-#{f}"
  scheme.archive_action.build_configuration = "Release-#{f}"
  scheme.save_as(PROJECT_PATH, f, true)
end

project.save
puts "BaraWidgets wired into #{PROJECT_PATH}"
puts "Runner phases: #{runner.build_phases.map(&:display_name).join(' -> ')}"
puts 'Next: open ios/Runner.xcworkspace, set the Team on Runner and BaraWidgets, then build (see BaraWidgets/README.md).'
