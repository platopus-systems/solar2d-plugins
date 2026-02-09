# Solar2D Plugins by Platopus Systems

Pre-built plugin binaries for [Solar2D](https://solar2d.com/) (formerly Corona SDK).

## Available Plugins

### SolarMQTT

Native MQTT 3.1.1 client plugin using [libmosquitto](https://mosquitto.org/) (Apple platforms) and [Eclipse Paho](https://eclipse.dev/paho/) (Android).

**Features**: TLS/SSL, Last Will and Testament, per-operation callbacks, QoS 0/1/2, username/password auth.

**Platforms**: iOS, tvOS, macOS simulator, Android.

#### Installation

Add to your `build.settings`:

```lua
settings = {
    plugins = {
        ["plugin.solarmqtt"] = {
            publisherId = "com.platopus",
            supportedPlatforms = {
                android   = { url="https://github.com/platopus-systems/solar2d-plugins/releases/latest/download/solarmqtt_android.tgz" },
                iphone    = { url="https://github.com/platopus-systems/solar2d-plugins/releases/latest/download/solarmqtt_iphone.tgz" },
                ["iphone-sim"] = { url="https://github.com/platopus-systems/solar2d-plugins/releases/latest/download/solarmqtt_iphone-sim.tgz" },
                appletvos = { url="https://github.com/platopus-systems/solar2d-plugins/releases/latest/download/solarmqtt_appletvos.tgz" },
                ["mac-sim"] = { url="https://github.com/platopus-systems/solar2d-plugins/releases/latest/download/solarmqtt_mac-sim.tgz" },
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

#### Quick Start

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

#### API Reference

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

#### Events

| Event | Key Fields | Description |
|-------|------------|-------------|
| `connected` | `sessionPresent` | Broker accepted connection |
| `disconnected` | `errorCode`, `errorMessage` | Connection closed (code 0 = clean) |
| `message` | `topic`, `payload`, `qos`, `retained` | Message received |
| `subscribed` | `topic`, `grantedQos` | Subscription confirmed |
| `published` | `mid` | Publish delivery confirmed |
| `unsubscribed` | `topic` | Unsubscription confirmed |
| `error` | `errorMessage`, `errorCode` | Connection or protocol error |

#### TLS/SSL

TLS is auto-enabled on port 8883. All platforms handle CA certificates automatically.

```lua
mqtt.connect({
    broker = "broker.emqx.io",
    port = 8883,
    clientId = "secure-device-" .. os.time(),
})
```

#### Last Will and Testament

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

## License

Plugin binaries are provided for use in Solar2D projects. SolarMQTT incorporates [libmosquitto](https://mosquitto.org/) (EPL-2.0) and [Eclipse Paho Java](https://eclipse.dev/paho/) (EPL-2.0).
