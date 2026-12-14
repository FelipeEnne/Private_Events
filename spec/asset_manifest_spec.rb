# frozen_string_literal: true

require 'sprockets'
require 'tmpdir'

RSpec.describe 'The precompiled asset manifest' do
  it 'can be read when the application boots after assets are compiled' do
    Dir.mktmpdir do |scratch_dir|
      File.write(File.join(scratch_dir, 'test.css'), 'body { color: black; }')
      asset_environment = Sprockets::Environment.new(scratch_dir)
      asset_environment.append_path(scratch_dir)
      compiled_assets = File.join(scratch_dir, 'compiled')
      Sprockets::Manifest.new(asset_environment, compiled_assets).compile('test.css')

      # Rails reads the existing manifest on a fresh boot after precompilation.
      manifest = Sprockets::Manifest.new(compiled_assets)
      expect(manifest.assets.fetch('test.css')).to match(/\Atest-[a-f0-9]+\.css\z/)
    end
  end
end
