package com.raddad.raddad

import android.app.Notification
import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification
import android.app.RemoteInput
import android.content.Intent

class WhatsAppListener : NotificationListenerService() {
    override fun onNotificationPosted(sbn: StatusBarNotification) {
        val p = AutoReply.config(this)
        if (!p.getBoolean("enabled", false) || !p.getBoolean("whatsapp", true) || sbn.packageName != "com.whatsapp") return
        val extras = sbn.notification.extras ?: return
        val sender = extras.getCharSequence(Notification.EXTRA_TITLE)?.toString()?.trim().orEmpty()
        val message = extras.getCharSequence(Notification.EXTRA_TEXT)?.toString().orEmpty()
        if (sender.isBlank() || message.isBlank() || sender.equals("WhatsApp", true)) return
        if (AutoReply.ignored(this, sender)) return
        val actions = sbn.notification.actions ?: return
        val action = actions.firstOrNull { a -> a.remoteInputs?.isNotEmpty() == true } ?: return
        try {
            val reply = AutoReply.response(this, message)
            val fill = Intent()
            val results = android.os.Bundle()
            action.remoteInputs!!.forEach { results.putCharSequence(it.resultKey, reply) }
            RemoteInput.addResultsToIntent(action.remoteInputs, fill, results)
            action.actionIntent.send(this, 0, fill)
            AutoReply.saveUnknown(this, sender)
        } catch (_: Exception) { }
    }
}
