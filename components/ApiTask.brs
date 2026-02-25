sub init()
  m.top.functionName = "run"
end sub

sub run()
  action = m.top.action
  backend = m.top.backend
  if backend = invalid or backend = "" then
    m.top.result = { ok: false, error: "backend_empty" }
    return
  end if

  if action = "load_channels" then
    m.top.result = loadChannels(backend)
    return
  else if action = "start_hls" then
    m.top.result = startSession(backend, m.top.streamUrl)
    return
  else if action = "heartbeat" then
    m.top.result = heartbeat(backend, m.top.streamId, m.top.viewerId)
    return
  else if action = "stop_hls" then
    m.top.result = stopSession(backend, m.top.streamId, m.top.viewerId)
    return
  end if

  m.top.result = { ok: false, error: "unknown_action" }
end sub

function baseUrl(base as String, path as String) as String
  b = base
  if Right(b, 1) = "/" then b = Left(b, Len(b)-1)
  p = path
  if Left(p, 1) <> "/" then p = "/" + p
  return b + p
end function

function urlEncode(value as String) as String
  ba = CreateObject("roByteArray")
  ba.FromAsciiString(value)
  out = ""
  for each b in ba
    c = Chr(b)
    if (b >= 48 and b <= 57) or (b >= 65 and b <= 90) or (b >= 97 and b <= 122) or c = "-" or c = "_" or c = "." or c = "~" then
      out = out + c
    else if c = " " then
      out = out + "%20"
    else
      out = out + "%" + Right("0" + LCase(Hex(b)), 2)
    end if
  end for
  return out
end function

function httpGetJson(url as String) as Object
  xfer = CreateObject("roUrlTransfer")
  xfer.SetCertificatesFile("common:/certs/ca-bundle.crt")
  xfer.InitClientCertificates()
  xfer.SetUrl(url)
  body = xfer.GetToString()
  if body = invalid or body = "" then return invalid
  return ParseJson(body)
end function

function httpGetText(url as String) as String
  xfer = CreateObject("roUrlTransfer")
  xfer.SetCertificatesFile("common:/certs/ca-bundle.crt")
  xfer.InitClientCertificates()
  xfer.SetUrl(url)
  return xfer.GetToString()
end function

function parseM3U(content as String) as Object
  result = []
  if content = invalid or content = "" then return result

  lines = content.Tokenize(Chr(10))
  currentTitle = ""
  for i = 0 to lines.Count()-1
    line = Trim(Replace(lines[i], Chr(13), ""))
    if line = "" then
    else if Left(line, 8) = "#EXTINF:" then
      commaPos = Instr(1, line, ",")
      if commaPos > 0 and commaPos < Len(line) then
        currentTitle = Mid(line, commaPos + 1)
      else
        currentTitle = "Canal"
      end if
    else if Left(line, 1) = "#" then
    else
      result.Push({ title: IIf(currentTitle = "", "Canal", currentTitle), url: line })
      currentTitle = ""
    end if
  end for

  return result
end function

function loadChannels(backend as String) as Object
  playlistsResp = httpGetJson(baseUrl(backend, "/api/playlists"))
  if playlistsResp = invalid or playlistsResp.playlists = invalid then
    return { ok: false, error: "playlists_error" }
  end if

  channels = []
  for each pl in playlistsResp.playlists
    if pl.url <> invalid and pl.url <> "" then
      txt = httpGetText(pl.url)
      parsed = parseM3U(txt)
      for each ch in parsed
        channels.Push(ch)
      end for
    end if
  end for

  return { ok: true, channels: channels }
end function

function startSession(backend as String, streamUrl as String) as Object
  if streamUrl = invalid or streamUrl = "" then return { ok: false, error: "stream_url_empty" }
  u = baseUrl(backend, "/api/start_hls?video_codec=copy_sd&audio_codec=aac&hls_format=ts&url=" + urlEncode(streamUrl))
  resp = httpGetJson(u)
  if resp = invalid then return { ok: false, error: "start_failed" }
  if resp.error <> invalid then return { ok: false, error: resp.error }

  hlsUrl = resp.hls_url
  if hlsUrl = invalid or hlsUrl = "" then return { ok: false, error: "hls_url_empty" }
  if Left(hlsUrl, 1) = "/" then hlsUrl = baseUrl(backend, hlsUrl)

  return {
    ok: true,
    stream_id: resp.stream_id,
    viewer_id: resp.viewer_id,
    hls_url: hlsUrl
  }
end function

function heartbeat(backend as String, streamId as String, viewerId as String) as Object
  if streamId = "" or viewerId = "" then return { ok: false }
  u = baseUrl(backend, "/api/heartbeat?stream_id=" + urlEncode(streamId) + "&viewer_id=" + urlEncode(viewerId))
  r = httpGetJson(u)
  return { ok: r <> invalid }
end function

function stopSession(backend as String, streamId as String, viewerId as String) as Object
  if streamId = "" or viewerId = "" then return { ok: false }
  u = baseUrl(backend, "/api/stop_hls?stream_id=" + urlEncode(streamId) + "&viewer_id=" + urlEncode(viewerId))
  r = httpGetJson(u)
  return { ok: r <> invalid }
end function
