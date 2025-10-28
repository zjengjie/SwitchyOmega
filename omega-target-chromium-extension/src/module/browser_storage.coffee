chromeApiPromisify = require('./chrome_api').chromeApiPromisify
OmegaTarget = require('omega-target')
Promise = OmegaTarget.Promise

# BrowserStorage for Manifest V3 using chrome.storage.session
# Migrated from localStorage to chrome.storage.session for Service Worker compatibility
class BrowserStorage extends OmegaTarget.Storage
  constructor: ->
    # Use chrome.storage.session API (Manifest V3)
    if chrome?.storage?.session
      @storage =
        get: chromeApiPromisify(chrome.storage.session, 'get')
        set: chromeApiPromisify(chrome.storage.session, 'set')
        remove: chromeApiPromisify(chrome.storage.session, 'remove')
        clear: chromeApiPromisify(chrome.storage.session, 'clear')
    else
      # Fallback to local storage if session storage not available
      @storage =
        get: chromeApiPromisify(chrome.storage.local, 'get')
        set: chromeApiPromisify(chrome.storage.local, 'set')
        remove: chromeApiPromisify(chrome.storage.local, 'remove')
        clear: chromeApiPromisify(chrome.storage.local, 'clear')

  get: (keys) ->
    keys ?= null
    Promise.resolve(@storage.get(keys)).catch((err) ->
      console.error('BrowserStorage get error:', err)
      Promise.reject(err)
    )

  set: (items) ->
    if Object.keys(items).length == 0
      return Promise.resolve({})
    Promise.resolve(@storage.set(items)).catch((err) ->
      console.error('BrowserStorage set error:', err)
      Promise.reject(err)
    )

  remove: (keys) ->
    if not keys?
      return Promise.resolve(@storage.clear())
    if Array.isArray(keys) and keys.length == 0
      return Promise.resolve({})
    Promise.resolve(@storage.remove(keys)).catch((err) ->
      console.error('BrowserStorage remove error:', err)
      Promise.reject(err)
    )

  watch: (keys, callback) ->
    BrowserStorage.watchers ?= []
    
    if Array.isArray(keys)
      keyMap = {}
      for key in keys
        keyMap[key] = true
      keys = keyMap

    watcher = {keys: keys, callback: callback}
    id = Date.now().toString()
    
    BrowserStorage.watchers.push({id: id, watcher: watcher})
    
    if not BrowserStorage.onChangedListenerInstalled
      chrome.storage.onChanged.addListener(BrowserStorage.onChangedListener)
      BrowserStorage.onChangedListenerInstalled = true
    
    return ->
      BrowserStorage.watchers = BrowserStorage.watchers.filter (item) ->
        item.id != id

  @onChangedListener: (changes, areaName) ->
    # Only listen to session storage changes (or local as fallback)
    return unless areaName == 'session' or areaName == 'local'
    
    map = null
    for item in BrowserStorage.watchers
      watcher = item.watcher
      match = watcher.keys == null
      if not match
        for own key of changes
          if watcher.keys[key]
            match = true
            break
      if match
        if not map?
          map = {}
          for own key, change of changes
            map[key] = change.newValue
        watcher.callback(map)

  @onChangedListenerInstalled: false
  @watchers: []

module.exports = BrowserStorage
