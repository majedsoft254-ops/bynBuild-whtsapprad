package com.raddad.raddad

import android.content.ContentProviderOperation
import android.content.Context
import android.net.Uri
import android.provider.ContactsContract
import java.util.Locale

object AutoReply {
    fun config(context: Context) = context.getSharedPreferences("raddad", Context.MODE_PRIVATE)
    fun ignored(context: Context, number: String): Boolean {
        val list = config(context).getString("ignored", "")!!.split(',', '\n', ';').map { normalize(it) }.filter { it.isNotEmpty() }
        val n = normalize(number)
        return list.any { n.endsWith(it) || it.endsWith(n) }
    }
    private fun normalize(s: String) = s.filter { it.isDigit() || it == '+' }.trimStart('+')
    fun response(context: Context, message: String): String {
        val p = config(context)
        val fixed = p.getString("reply", "مرحباً! وصلتني رسالتك، سأرد عليك في أقرب وقت.") ?: "مرحباً!"
        if (p.getString("mode", "جاهز") != "ذكي") return fixed
        val m = message.lowercase(Locale.ROOT)
        return when {
            listOf("سلام", "مرحبا", "اهلا", "hello", "hi ").any { m.contains(it) } -> "وعليكم السلام، أهلاً بك! وصلتني رسالتك وسأرد عليك قريباً."
            listOf("شكرا", "شكراً", "thanks").any { m.contains(it) } -> "العفو، يسعدني خدمتك!"
            listOf("كيف", "how are").any { m.contains(it) } -> "بخير، شكراً لسؤالك! سأعود إليك بالتفصيل قريباً."
            else -> fixed
        }
    }
    fun saveUnknown(context: Context, number: String) {
        if (!config(context).getBoolean("saveUnknown", false)) return
        try {
            val cursor = context.contentResolver.query(ContactsContract.CommonDataKinds.Phone.CONTENT_FILTER_URI.buildUpon().appendPath(Uri.encode(number)).build(), arrayOf(ContactsContract.CommonDataKinds.Phone._ID), null, null, null)
            val exists = cursor?.use { it.moveToFirst() } ?: false
            if (!exists) {
                val ops = ArrayList<ContentProviderOperation>()
                ops.add(ContentProviderOperation.newInsert(ContactsContract.RawContacts.CONTENT_URI).withValue(ContactsContract.RawContacts.ACCOUNT_TYPE, null).withValue(ContactsContract.RawContacts.ACCOUNT_NAME, null).build())
                ops.add(ContentProviderOperation.newInsert(ContactsContract.Data.CONTENT_URI).withValueBackReference(ContactsContract.Data.RAW_CONTACT_ID, 0).withValue(ContactsContract.Data.MIMETYPE, ContactsContract.CommonDataKinds.StructuredName.CONTENT_ITEM_TYPE).withValue(ContactsContract.CommonDataKinds.StructuredName.DISPLAY_NAME, "رقم تلقائي $number").build())
                ops.add(ContentProviderOperation.newInsert(ContactsContract.Data.CONTENT_URI).withValueBackReference(ContactsContract.Data.RAW_CONTACT_ID, 0).withValue(ContactsContract.Data.MIMETYPE, ContactsContract.CommonDataKinds.Phone.CONTENT_ITEM_TYPE).withValue(ContactsContract.CommonDataKinds.Phone.NUMBER, number).withValue(ContactsContract.CommonDataKinds.Phone.TYPE, ContactsContract.CommonDataKinds.Phone.TYPE_MOBILE).build())
                context.contentResolver.applyBatch(ContactsContract.AUTHORITY, ops)
            }
        } catch (_: Exception) { }
    }
}
