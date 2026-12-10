package com.example.siaheh

import android.app.Activity

/**
 * Cafe Bazaar / Myket in-app billing bridge (`com.example.siaheh/billing`).
 *
 * Replace the return payload in [handlePurchase] and [handleRestore] with your
 * Poolakey / Myket IAB call once your market RSA public key and SKU IDs
 * (`siaheh_pro_annual`, `siaheh_pro_lifetime`) are configured.
 *
 * Both Bazaar and Myket IAB communicate with the installed store app over
 * Android IPC/AIDL, preserving Siaheh's zero-`INTERNET`-permission guarantee.
 */
object ProBillingBridge {
    fun handlePurchase(
        activity: Activity,
        sku: String,
        isSubscription: Boolean,
    ): Map<String, Any?> {
        // TODO: Connect Poolakey (Bazaar) or Myket IAB SDK using your RSA key.
        return mapOf(
            "status" to "storeUnavailable",
            "plan" to if (isSubscription) "annual" else "lifetime",
            "message" to "درگاه پرداخت بازار/مایکت هنوز پیکربندی نشده است",
        )
    }

    fun handleRestore(activity: Activity): Map<String, Any?> {
        // TODO: Query Poolakey / Myket purchased & subscribed SKUs.
        return mapOf(
            "status" to "storeUnavailable",
            "message" to "درگاه پرداخت بازار/مایکت هنوز پیکربندی نشده است",
        )
    }
}
