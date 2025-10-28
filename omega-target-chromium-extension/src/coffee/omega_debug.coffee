window.OmegaDebug =
  getProjectVersion: ->
    chrome.runtime.getManifest().version
  getExtensionVersion: ->
    chrome.runtime.getManifest().version
  downloadLog: ->
    # Get log from chrome.storage.session (Manifest V3)
    chrome.storage.session.get(['log']).then (result) ->
      logContent = result.log || ''
      blob = new Blob [logContent], {type: "text/plain;charset=utf-8"}
      filename = "OmegaLog_#{Date.now()}.txt"

      if browser?.downloads?.download?
        url = URL.createObjectURL(blob)
        browser.downloads.download({url: url, filename: filename})
      else
        saveAs(blob, filename)
  resetOptions: ->
    # Clear both local and session storage (Manifest V3)
    chrome.storage.local.clear()
    chrome.storage.session.clear()
    # Prevent options loading from sync storage after reload.
    chrome.storage.session.set({'syncOptions': '"conflict"'}).then ->
      chrome.runtime.reload()
  reportIssue: ->
    url = 'https://github.com/FelisCatus/SwitchyOmega/issues/new?title=&body='
    finalUrl = url
    try
      projectVersion = OmegaDebug.getProjectVersion()
      extensionVersion = OmegaDebug.getExtensionVersion()
      env =
        extensionVersion: extensionVersion
        projectVersion: extensionVersion
        userAgent: navigator.userAgent
      body = chrome.i18n.getMessage('popup_issueTemplate', [
        env.projectVersion, env.userAgent
      ])
      body ||= """
        \n\n
        <!-- Please write your comment ABOVE this line. -->
        SwitchyOmega #{env.projectVersion}
        #{env.userAgent}
      """
      finalUrl = url + encodeURIComponent(body)
      # Get last error from chrome.storage.session (Manifest V3)
      chrome.storage.session.get(['logLastError']).then (result) ->
        err = result.logLastError
        if err
          body += "\n```\n#{err}\n```"
          finalUrl = (url + encodeURIComponent(body)).substr(0, 2000)
        
        chrome.tabs.create(url: finalUrl)
