Pod::Spec.new do |s|
  s.name = 'SecureHttpPlugin'
  s.version = '1.0.0'
  s.summary = 'Native HTTP plugin for CeruMusic iOS'
  s.homepage = 'https://github.com/timeshiftsauce/CeruMusic'
  s.license = { :type => 'MIT' }
  s.author = { 'CeruMusic' => 'dev@ceru.shiqianjiang.cn' }
  s.source = { :path => '.' }
  s.source_files = '*.swift'
  s.platform = :ios, '13.0'
  s.dependency 'Capacitor'
  s.swift_version = '5.0'
end
