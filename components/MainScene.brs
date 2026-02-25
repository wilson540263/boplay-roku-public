sub init()
  m.list = m.top.findNode("channelList")
  m.video = m.top.findNode("video")
  m.status = m.top.findNode("status")
  m.timer = m.top.findNode("heartbeatTimer")
  m.task = m.top.findNode("apiTask")

  m.channels = []
  m.pendingAction = ""
  m.session = invalid

  m.list.observeField("itemSelected", "onItemSelected")
  m.task.observeField("result", "onTaskResult")
  m.timer.observeField("fire", "onHeartbeatTick")
  m.video.observeField("state", "onVideoStateChanged")

  if m.top.backendBaseUrl = invalid or m.top.backendBaseUrl = "" then
    m.top.backendBaseUrl = "https://tv.boplay.com.ar"
  end if

  m.top.setFocus(true)
  loadChannels()
end sub

sub loadChannels()
  m.status.text = "Cargando canales..."
  m.pendingAction = "load_channels"
  m.task.backend = m.top.backendBaseUrl
  m.task.action = "load_channels"
  m.task.control = "RUN"
end sub

sub onTaskResult()
  result = m.task.result
  if result = invalid then return

  if m.pendingAction = "load_channels" then
    handleLoadChannels(result)
  else if m.pendingAction = "start_hls" then
    handleStartHls(result)
  end if
end sub

sub handleLoadChannels(result as Object)
  if result.ok <> true or result.channels = invalid or result.channels.Count() = 0 then
    m.status.text = "No se pudieron cargar canales"
    return
  end if

  m.channels = result.channels
  rows = CreateObject("roSGNode", "ContentNode")
  for each ch in m.channels
    item = rows.CreateChild("ContentNode")
    item.title = ch.title
  end for
  m.list.content = rows
  m.list.jumpToItem = 0
  m.list.setFocus(true)
  m.status.text = "Selecciona un canal y presiona OK"
end sub

sub onItemSelected()
  idx = m.list.itemSelected
  if idx < 0 or idx >= m.channels.Count() then return

  ch = m.channels[idx]
  m.pendingAction = "start_hls"
  m.status.text = "Iniciando: " + ch.title

  m.task.backend = m.top.backendBaseUrl
  m.task.streamUrl = ch.url
  m.task.action = "start_hls"
  m.task.control = "RUN"
end sub

sub handleStartHls(result as Object)
  if result.ok <> true then
    m.status.text = "No se pudo iniciar stream"
    return
  end if

  m.session = {
    stream_id: result.stream_id
    viewer_id: result.viewer_id
  }

  content = CreateObject("roSGNode", "ContentNode")
  content.streamformat = "hls"
  content.url = result.hls_url
  content.title = "TV7"

  m.video.content = content
  m.video.control = "play"
  m.timer.control = "start"
  m.status.text = "Reproduciendo..."
end sub

sub onHeartbeatTick()
  if m.session = invalid then return
  m.task.backend = m.top.backendBaseUrl
  m.task.streamId = m.session.stream_id
  m.task.viewerId = m.session.viewer_id
  m.task.action = "heartbeat"
  m.task.control = "RUN"
end sub

sub onVideoStateChanged()
  st = m.video.state
  if st = "error" then
    m.status.text = "Error de reproducción"
  else if st = "finished" then
    m.status.text = "Reproducción finalizada"
    stopSession()
  else if st = "playing" then
    m.status.text = "Reproduciendo..."
  else if st = "buffering" then
    m.status.text = "Buffering..."
  end if
end sub

sub stopSession()
  m.timer.control = "stop"
  if m.session = invalid then return

  m.task.backend = m.top.backendBaseUrl
  m.task.streamId = m.session.stream_id
  m.task.viewerId = m.session.viewer_id
  m.task.action = "stop_hls"
  m.task.control = "RUN"
  m.session = invalid
end sub

function onKeyEvent(key as String, press as Boolean) as Boolean
  if press = false then return false

  if key = "back" then
    stopSession()
    m.video.control = "stop"
    return false
  end if

  if key = "OK" then
    if m.video.hasFocus() then
      return false
    end if
  end if

  return false
end function
