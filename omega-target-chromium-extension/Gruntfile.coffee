module.exports = (grunt) ->
  require('load-grunt-config')(grunt)
  require('./grunt-po2crx')(grunt)

  grunt.registerTask 'chromium-manifest', ->
    manifest = grunt.file.readJSON('overlay/manifest.json')
    # Remove downloads permission for Chromium (optional for MV3)
    manifest.permissions = manifest.permissions.filter (p) -> p != 'downloads'
    # Remove Firefox-specific applications field
    delete manifest.applications
    grunt.file.write('tmp/manifest.json', JSON.stringify(manifest, null, 2))
