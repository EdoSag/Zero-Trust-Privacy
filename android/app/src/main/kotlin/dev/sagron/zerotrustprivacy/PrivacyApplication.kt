package dev.sagron.zerotrustprivacy

import android.app.Application
import bz.zerotrust.core.ZtBackgroundEngine

/**
 * Starts before anything else of the app, also when Android starts the
 * daily check with no screen: gives the check's engine the app's own
 * channels (the phone probe and the daily check's, see DailyCheck.kt).
 */
class PrivacyApplication : Application() {
    override fun onCreate() {
        super.onCreate()
        ZtBackgroundEngine.setSetup { context, engine, entrypoint ->
            if (entrypoint == "dailyCheck") DailyCheck.attach(context, engine)
        }
    }
}
