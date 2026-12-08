Pod::Spec.new do |s|
  s.name             = 'liquid_glass_lens'
  s.version          = '0.1.0'
  s.summary          = 'Reports Reduce Transparency and Increase Contrast to Liquid Glass for Flutter.'
  s.description      = <<-DESC
Reports Reduce Transparency and Increase Contrast to Liquid Glass for Flutter.
                       DESC
  s.homepage         = 'https://github.com/getmydia/liquid_glass_lens'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'liquid_glass_lens authors' => 'arsfeld@gmail.com' }
  s.source           = { :path => '.' }
  s.source_files = 'liquid_glass_lens/Sources/liquid_glass_lens/**/*'
  s.dependency 'Flutter'
  s.platform = :ios, '15.0'

  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES', 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386' }
  s.swift_version = '5.0'

end
