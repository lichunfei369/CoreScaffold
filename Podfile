
 platform :ios, '16.0'

target 'CoreScaffold' do
  # Comment the next line if you don't want to use dynamic frameworks
  use_frameworks!

  pod 'SnapKit'  #(5.7.1)
  pod 'Moya', '~> 15.0'
  pod 'MJRefresh' #(3.7.9)
  pod 'Kingfisher'#(7.11.0)

  target 'CoreScaffoldTests' do
    inherit! :search_paths
    # Pods for testing
  end

  target 'CoreScaffoldUITests' do
    # Pods for testing
  end

end

post_install do |installer|
  installer.generated_projects.each do |project|
    project.targets.each do |target|
        target.build_configurations.each do |config|
            config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '16.0'
         end
    end
  end
end
