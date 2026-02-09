# Solar2D Plugins by Platopus Systems

Pre-built plugin binaries for [Solar2D](https://solar2d.com/) (formerly Corona SDK).

## Available Plugins

| Plugin | Description | Platforms |
|--------|-------------|-----------|
| **SolarMQTT** | MQTT 3.1.1 client (libmosquitto + Eclipse Paho) | iOS, tvOS, macOS sim, Android |
| **SolarWebSockets** | WebSocket client (Jetfire + Java-WebSocket) | iOS, tvOS, macOS sim, Android |

## macOS Simulator Setup

For local development in the Corona Simulator, run the install script to download and install both plugin dylibs:

```bash
bash install-plugins.sh
```

Uses `curl` (no `gh` CLI required). Downloads the latest releases, extracts dylibs, ad-hoc codesigns, and installs to `~/Library/Application Support/Corona/Simulator/Plugins/`.

## Installation (build.settings)

Add to your `build.settings`:

```lua
settings = {
    plugins = {
        ["plugin.solarmqtt"] = {
            publisherId = "com.platopus",
            supportedPlatforms = {
                android   = { url="https://github.com/platopus-systems/solar2d-plugins/releases/download/solarmqtt-latest/solarmqtt_android.tgz" },
                iphone    = { url="https://github.com/platopus-systems/solar2d-plugins/releases/download/solarmqtt-latest/solarmqtt_iphone.tgz" },
                ["iphone-sim"] = { url="https://github.com/platopus-systems/solar2d-plugins/releases/download/solarmqtt-latest/solarmqtt_iphone-sim.tgz" },
                appletvos = { url="https://github.com/platopus-systems/solar2d-plugins/releases/download/solarmqtt-latest/solarmqtt_appletvos.tgz" },
                ["mac-sim"] = { url="https://github.com/platopus-systems/solar2d-plugins/releases/download/solarmqtt-latest/solarmqtt_mac-sim.tgz" },
            },
        },
        ["plugin.solarwebsockets"] = {
            publisherId = "com.platopus",
            supportedPlatforms = {
                android   = { url="https://github.com/platopus-systems/solar2d-plugins/releases/download/solarwebsockets-latest/solarwebsockets_android.tgz" },
                iphone    = { url="https://github.com/platopus-systems/solar2d-plugins/releases/download/solarwebsockets-latest/solarwebsockets_iphone.tgz" },
                ["iphone-sim"] = { url="https://github.com/platopus-systems/solar2d-plugins/releases/download/solarwebsockets-latest/solarwebsockets_iphone-sim.tgz" },
                appletvos = { url="https://github.com/platopus-systems/solar2d-plugins/releases/download/solarwebsockets-latest/solarwebsockets_appletvos.tgz" },
                ["mac-sim"] = { url="https://github.com/platopus-systems/solar2d-plugins/releases/download/solarwebsockets-latest/solarwebsockets_mac-sim.tgz" },
            },
        },
    },

    android = {
        usesPermissions = {
            "android.permission.INTERNET",
            "android.permission.ACCESS_NETWORK_STATE",
        },
    },
}
```

---

## SolarMQTT

Native MQTT 3.1.1 client plugin using [libmosquitto](https://mosquitto.org/) (Apple platforms) and [Eclipse Paho](https://eclipse.dev/paho/) (Android).

**Features**: TLS/SSL, Last Will and Testament, per-operation callbacks, QoS 0/1/2, username/password auth.

### Quick Start

```lua
local mqtt = require("plugin.solarmqtt")

local function onMqttEvent(event)
    if event.name == "connected" then
        print("Connected!")
        mqtt.subscribe("my/topic", 1)
    elseif event.name == "message" then
        print("Received: " .. event.payload)
    elseif event.name == "error" then
        print("Error: " .. event.errorMessage)
    end
end

mqtt.init(onMqttEvent)
mqtt.connect({
    broker = "broker.emqx.io",
    port = 1883,
    clientId = "my-device-" .. os.time(),
})
```

### API Reference

| Function | Description |
|----------|-------------|
| `mqtt.init(listener)` | Register event listener |
| `mqtt.connect(options)` | Connect to broker (supports TLS, auth, LWT) |
| `mqtt.subscribe(topic, qos [, callback])` | Subscribe to topic |
| `mqtt.unsubscribe(topic [, callback])` | Unsubscribe from topic |
| `mqtt.publish(topic, payload, options [, callback])` | Publish message |
| `mqtt.disconnect([callback])` | Disconnect from broker |
| `mqtt.VERSION` | Plugin version string |
| `mqtt.BUILD` | Plugin build number |

### Events

| Event | Key Fields | Description |
|-------|------------|-------------|
| `connected` | `sessionPresent` | Broker accepted connection |
| `disconnected` | `errorCode`, `errorMessage` | Connection closed (code 0 = clean) |
| `message` | `topic`, `payload`, `qos`, `retained` | Message received |
| `subscribed` | `topic`, `grantedQos` | Subscription confirmed |
| `published` | `mid` | Publish delivery confirmed |
| `unsubscribed` | `topic` | Unsubscription confirmed |
| `error` | `errorMessage`, `errorCode` | Connection or protocol error |

### TLS/SSL

TLS is auto-enabled on port 8883. All platforms handle CA certificates automatically.

```lua
mqtt.connect({
    broker = "broker.emqx.io",
    port = 8883,
    clientId = "secure-device-" .. os.time(),
})
```

### Last Will and Testament

```lua
mqtt.connect({
    broker = "broker.emqx.io",
    port = 1883,
    clientId = "device-01",
    will = {
        topic = "devices/device-01/status",
        payload = "offline-unexpected",
        qos = 1,
        retain = true,
    },
})
```

---

## SolarWebSockets

WebSocket client plugin using [Jetfire](https://github.com/acmacalister/jetfire) (Apple platforms) and [Java-WebSocket](https://github.com/TooTallNate/Java-WebSocket) (Android).

**Features**: WSS (TLS), text and binary messages, real-time bidirectional communication.

### Quick Start

```lua
local ws = require("plugin.solarwebsockets")

ws.init(function(event)
    if event.name == "join" then
        print("Connected!")
        ws.send("Hello from Solar2D")
    elseif event.name == "message" then
        print("Received: " .. event.data)
    elseif event.name == "leave" then
        print("Disconnected")
    end
end)

ws.connect("wss://echo.websocket.org")
```

### API Reference

| Function | Description |
|----------|-------------|
| `ws.init(listener)` | Register event listener |
| `ws.connect(url)` | Connect to WebSocket server |
| `ws.send(message)` | Send text message |
| `ws.disconnect()` | Close connection |
| `ws.VERSION` | Plugin version string |

---

## Release Strategy

Each plugin has its own "latest pointer" release tag in this repo:

- `solarmqtt-latest` -- always contains the most recent SolarMQTT binaries
- `solarwebsockets-latest` -- always contains the most recent SolarWebSockets binaries

These are automatically updated by CI when a new version tag is pushed to the respective source repos.

## License

SolarMQTT incorporates [libmosquitto](https://mosquitto.org/) (EPL-2.0) and [Eclipse Paho Java](https://eclipse.dev/paho/) (EPL-2.0). SolarWebSockets incorporates [Jetfire](https://github.com/acmacalister/jetfire) (Apache-2.0) and [Java-WebSocket](https://github.com/TooTallNate/Java-WebSocket) (MIT).
