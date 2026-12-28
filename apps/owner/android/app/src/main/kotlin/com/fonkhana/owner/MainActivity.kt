package com.fonkhana.owner

import android.net.ConnectivityManager
import android.net.Network
import android.net.NetworkCapabilities
import android.net.NetworkRequest
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity: FlutterActivity() {
    @Volatile private var found: Network? = null
    @Volatile private var keeps = true

    private val wifi = object : ConnectivityManager.NetworkCallback() {
        override fun onAvailable(network: Network) {
            found = network
            if (keeps) connectivity.bindProcessToNetwork(network)
        }

        override fun onLost(network: Network) {
            if (found == network) found = null
            if (connectivity.boundNetworkForProcess == network) {
                connectivity.bindProcessToNetwork(null)
            }
        }
    }

    private val connectivity by lazy {
        getSystemService(CONNECTIVITY_SERVICE) as ConnectivityManager
    }

    /**
     * The shop's computer is on the Wi-Fi. When that has no internet, Android
     * sends apps through mobile data, where the computer cannot be reached.
     */
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val request = NetworkRequest.Builder()
            .addTransportType(NetworkCapabilities.TRANSPORT_WIFI)
            .removeCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET)
            .build()
        connectivity.registerNetworkCallback(request, wifi)
    }

    override fun onDestroy() {
        connectivity.unregisterNetworkCallback(wifi)
        connectivity.bindProcessToNetwork(null)
        super.onDestroy()
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        EnvironmentChannel.setup(flutterEngine)
        // Google Drive is downloaded through whatever has internet.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "shop/network")
            .setMethodCallHandler { call, result ->
                if (call.method == "keepToWifi") {
                    keeps = call.arguments as Boolean
                    connectivity.bindProcessToNetwork(if (keeps) found else null)
                    result.success(null)
                } else {
                    result.notImplemented()
                }
            }
    }
}
