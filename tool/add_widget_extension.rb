#!/usr/bin/env ruby
# Wires the TazbitWidget extension target into ios/Runner.xcodeproj.
# Idempotent: re-running on an already-patched project changes nothing.
require 'xcodeproj'

PROJECT_PATH = 'ios/Runner.xcodeproj'
EXT_NAME     = 'TazbitWidget'
EXT_FOLDER   = 'TazbitWidget'
DEPLOYMENT   = '16.2'

# معرّف جديد عشان القديم متسجل قبل كده على حساب أبل (خطأ 9401 وقت التوقيع).
# ده بيتثبت كتطبيق جديد جنب القديم.
FORCED_APP_ID = 'com.mohamednasser.tazbitmawaidi2'

def fail!(msg)
  warn "!! #{msg}"
  exit 1
end

project = Xcodeproj::Project.open(PROJECT_PATH)
runner  = project.targets.find { |t| t.name == 'Runner' }
fail!('Runner target not found') if runner.nil?

if project.targets.any? { |t| t.name == EXT_NAME }
  puts '== extension target already present, nothing to do'
  exit 0
end

base = runner.build_configurations.first.build_settings
app_id = base['PRODUCT_BUNDLE_IDENTIFIER'].to_s.gsub('"', '')
fail!('Runner has no PRODUCT_BUNDLE_IDENTIFIER') if app_id.empty?
app_id = app_id.gsub('$(PRODUCT_NAME:rfc1034identifier)', 'Runner')
version = base['MARKETING_VERSION'].to_s.gsub('"', '')
version = '1.0.0' if version.empty?
build_no = base['CURRENT_PROJECT_VERSION'].to_s.gsub('"', '')
build_no = '1' if build_no.empty?
# Runner بياخد الأرقام من متغيرات Flutter ($(FLUTTER_BUILD_NUMBER))، والإضافة
# مش شايفاها فبتطلع فاضية. ناخد القيم الحقيقية من pubspec.yaml.
pub_name, pub_build = File.read('pubspec.yaml')[/^version:\s*(\S+)/, 1].to_s.split('+')
version = (pub_name || '1.0.0') if version.include?('$')
build_no = (pub_build || '1') if build_no.include?('$')
app_id = FORCED_APP_ID
runner.build_configurations.each do |config|
  config.build_settings['PRODUCT_BUNDLE_IDENTIFIER'] = app_id
end
puts "== app bundle id: #{app_id}  version #{version} (#{build_no})"

ext = project.new_target(:app_extension, EXT_NAME, :ios, DEPLOYMENT)
group = project.main_group.new_group(EXT_NAME, EXT_FOLDER)

widget_ref = group.new_reference('TazbitWidget.swift')
attrs_ref  = group.new_reference('NextAppointmentAttributes.swift')
bridge_ref = group.new_reference('LiveActivityBridge.swift')

# Extension compiles the widget UI + the shared attributes struct.
ext.add_file_references([widget_ref, attrs_ref])
# Runner compiles the shared attributes + the MethodChannel bridge.
runner.add_file_references([attrs_ref, bridge_ref])

ext.build_configurations.each do |config|
  s = config.build_settings
  s['PRODUCT_BUNDLE_IDENTIFIER'] = "#{app_id}.TazbitWidget"
  s['PRODUCT_NAME'] = '$(TARGET_NAME)'
  s['INFOPLIST_FILE'] = "#{EXT_FOLDER}/Info.plist"
  s['GENERATE_INFOPLIST_FILE'] = 'NO'
  s['MARKETING_VERSION'] = version
  s['CURRENT_PROJECT_VERSION'] = build_no
  s['IPHONEOS_DEPLOYMENT_TARGET'] = DEPLOYMENT
  s['SWIFT_VERSION'] = '5.0'
  s['TARGETED_DEVICE_FAMILY'] = '1'
  s['SKIP_INSTALL'] = 'YES'
  s['CODE_SIGN_STYLE'] = 'Automatic'
  s['LD_RUNPATH_SEARCH_PATHS'] = ['$(inherited)', '@executable_path/Frameworks', '@executable_path/../../Frameworks']
  s.delete('ASSETCATALOG_COMPILER_GLOBAL_ACCENT_COLOR_NAME')
  s.delete('INFOPLIST_KEY_UIApplicationSceneManifest_Generation')
  s.delete('INFOPLIST_KEY_UILaunchStoryboardName')
end

runner.add_dependency(ext)

embed = runner.build_phases.find do |p|
  p.respond_to?(:symbol_dst_subfolder_spec) && p.symbol_dst_subfolder_spec == :plug_ins
end
if embed.nil?
  embed = runner.new_copy_files_build_phase('Embed Foundation Extensions')
  embed.dst_subfolder_spec = '13'
end
embed.add_file_reference(ext.product_reference, true)

# Run the embed phase before Flutter's "Thin Binary" script, otherwise Xcode
# reports "Cycle inside Runner".
begin
  names = runner.build_phases.map { |p| p.respond_to?(:name) ? p.name.to_s : '' }
  if names.include?('Thin Binary')
    runner.build_phases.delete(embed)
    thin = runner.build_phases.map { |p| p.respond_to?(:name) ? p.name.to_s : '' }.index('Thin Binary')
    runner.build_phases.insert(thin, embed)
    puts '== embed phase moved before Thin Binary'
  else
    puts '== no Thin Binary phase; embed phase left appended'
  end
rescue StandardError => e
  puts "== could not reorder build phases (#{e.class}: #{e.message}); left appended"
end

project.save
puts "== saved #{PROJECT_PATH}"
