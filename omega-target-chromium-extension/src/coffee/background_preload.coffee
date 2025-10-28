window.UglifyJS_NoUnsafeEval = true
# Initialize log storage in chrome.storage.session (Manifest V3)
if chrome?.storage?.session
  chrome.storage.session.set({log: '', logLastError: ''}).catch (err) ->
    console.error('Failed to initialize log storage:', err)
else
  console.warn('chrome.storage.session not available')

window.OmegaContextMenuQuickSwitchHandler = -> null

if chrome.contextMenus?
  # We don't need this API. However its presence indicates that Chrome >= 35
  # which provides info.checked we need in contextMenu callback.
  # https://developer.chrome.com/extensions/contextMenus
  if chrome.i18n.getUILanguage?
    # We must create the menu item here before others to make it first in menu.
    chrome.contextMenus.create({
      id: 'enableQuickSwitch'
      title: chrome.i18n.getMessage('contextMenu_enableQuickSwitch')
      type: 'checkbox'
      checked: false
      contexts: ["action"]
      onclick: (info) -> window.OmegaContextMenuQuickSwitchHandler(info)
    })

  chrome.contextMenus.create({
    title: chrome.i18n.getMessage('popup_reportIssues')
    contexts: ["action"]
    onclick: OmegaDebug.reportIssue
  })

  chrome.contextMenus.create({
    title: chrome.i18n.getMessage('popup_errorLog')
    contexts: ["action"]
    onclick: OmegaDebug.downloadLog
  })
