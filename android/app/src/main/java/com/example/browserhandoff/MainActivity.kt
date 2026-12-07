package com.example.browserhandoff

import android.Manifest
import android.app.Activity
import android.content.pm.PackageManager
import android.os.Build
import android.os.Bundle
import android.telephony.TelephonyManager
import android.view.View
import android.view.inputmethod.InputMethodManager
import android.content.Context
import android.widget.Button
import android.widget.EditText
import android.widget.TextView
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat

class MainActivity : Activity() {
    private lateinit var codeInput: EditText
    private lateinit var sendButton: Button
    private lateinit var statusText: TextView

    companion object {
        private const val CALL_PHONE_REQUEST = 1001
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(R.layout.activity_main)

        codeInput = findViewById(R.id.phoneNumberInput)
        sendButton = findViewById(R.id.openDialerButton)
        statusText = findViewById(R.id.ussdStatus)

        sendButton.setOnClickListener { sendUssd() }
    }

    private fun sendUssd() {
        val code = codeInput.text.toString().trim()
        if (code.isEmpty()) {
            codeInput.error = "Enter a USSD code"
            codeInput.requestFocus()
            return
        }
        if (!code.startsWith("*") || !code.endsWith("#")) {
            codeInput.error = "USSD codes usually start with * and end with #"
            codeInput.requestFocus()
            return
        }
        if (!packageManager.hasSystemFeature(PackageManager.FEATURE_TELEPHONY)) {
            statusText.text = "This device does not have cellular telephony."
            return
        }
        if (ContextCompat.checkSelfPermission(this, Manifest.permission.CALL_PHONE)
            != PackageManager.PERMISSION_GRANTED
        ) {
            ActivityCompat.requestPermissions(
                this,
                arrayOf(Manifest.permission.CALL_PHONE),
                CALL_PHONE_REQUEST
            )
            return
        }

        (getSystemService(Context.INPUT_METHOD_SERVICE) as InputMethodManager)
            .hideSoftInputFromWindow(codeInput.windowToken, 0)
        sendButton.isEnabled = false
        statusText.text = "Sending $code…"

        try {
            val telephonyManager = getSystemService(TELEPHONY_SERVICE) as TelephonyManager
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                telephonyManager.sendUssdRequest(
                    code,
                    object : TelephonyManager.UssdResponseCallback() {
                        override fun onReceiveUssdResponse(
                            telephonyManager: TelephonyManager,
                            request: String,
                            response: CharSequence
                        ) {
                            showResult("Response:\n$response")
                        }

                        override fun onReceiveUssdResponseFailed(
                            telephonyManager: TelephonyManager,
                            request: String,
                            failureCode: Int
                        ) {
                            showResult("USSD request failed (code $failureCode). Check signal, SIM, and code, then try again.")
                        }
                    },
                    null
                )
            } else {
                showResult("USSD requests require Android 8.0 or later.")
            }
        } catch (e: SecurityException) {
            showResult("Phone permission is needed to send USSD.")
        } catch (e: Exception) {
            showResult("Could not send USSD: ${e.localizedMessage ?: "unknown error"}")
        }
    }

    private fun showResult(message: String) {
        runOnUiThread {
            statusText.text = message
            sendButton.isEnabled = true
        }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == CALL_PHONE_REQUEST) {
            if (grantResults.firstOrNull() == PackageManager.PERMISSION_GRANTED) {
                sendUssd()
            } else {
                statusText.text = "Phone permission was denied. Grant it to send USSD codes."
                sendButton.isEnabled = true
            }
        }
    }
}
