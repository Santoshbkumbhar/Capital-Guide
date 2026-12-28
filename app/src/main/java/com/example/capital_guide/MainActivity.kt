package com.example.capital_guide

import android.app.AlertDialog
import android.content.*
import android.graphics.*
import android.graphics.drawable.GradientDrawable
import android.os.Bundle
import android.text.InputType
import android.view.*
import android.widget.*
import androidx.activity.*
import androidx.appcompat.app.AppCompatActivity
import androidx.core.view.*
import org.json.*
import java.util.*
import java.text.*
import javax.crypto.SecretKeyFactory
import javax.crypto.spec.PBEKeySpec
import java.security.*
import android.util.Base64

class MainActivity : AppCompatActivity() {
    private val ink = 0xff142c32.toInt()
    private val green = 0xff00765e.toInt()
    private val mint = 0xffbcf5d6.toInt()
    private val gray = 0xff536870.toInt()
    private val red = 0xffad4033.toInt()
    private val white = Color.WHITE
    private val prefs by lazy { getSharedPreferences("guide", MODE_PRIVATE) }
    private lateinit var root: LinearLayout
    private lateinit var body: LinearLayout
    private var user = ""
    private var month = Calendar.getInstance()
    private val period get() = SimpleDateFormat("MMM yyyy", Locale.ENGLISH).format(month.time)
    private val key get() = "$user/$period"
    private var page = "Home"
    private val tabs = listOf("Home","Activity","Reports","Tools","Learn")
    private val groups = listOf("Food","Travel","Housing","Shopping","Health","Bills","Other")
    private fun dp(n:Int) = (n * resources.displayMetrics.density).toInt()
    private fun money(n:Long) = "₹" + NumberFormat.getNumberInstance(Locale.forLanguageTag("en-IN")).apply {
        maximumFractionDigits = 2
    }.format(n.toBigDecimal().movePointLeft(2))

    override fun onCreate(state: Bundle?) {
        delegate.localNightMode = androidx.appcompat.app.AppCompatDelegate.MODE_NIGHT_NO
        super.onCreate(state)
        enableEdgeToEdge()
        setContentView(R.layout.activity_main)
        root = findViewById(R.id.main)
        ViewCompat.setOnApplyWindowInsetsListener(root) { v, i ->
            val b = i.getInsets(WindowInsetsCompat.Type.systemBars() or WindowInsetsCompat.Type.ime())
            v.setPadding(b.left,b.top,b.right,b.bottom)
            i
        }
        onBackPressedDispatcher.addCallback(this) {
            if (user.isEmpty()) finish()
            else if (page == "Home" && root.childCount > 1) logout() else show("Home")
        }
        auth()
    }

    private fun screen() {
        root.removeAllViews()
        body = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(dp(18),dp(16),dp(18),dp(18))
        }
        root.addView(ScrollView(this).apply { addView(body) }, LinearLayout.LayoutParams(-1,0,1f))
    }
    private fun LinearLayout.box(color:Int = white, horizontal:Boolean = false): LinearLayout {
        val box = LinearLayout(context).apply {
            orientation = if (horizontal) LinearLayout.HORIZONTAL else LinearLayout.VERTICAL
            gravity = Gravity.CENTER_VERTICAL
            if(color != 0) {
                background = GradientDrawable().apply { setColor(color); cornerRadius = dp(20).toFloat() }
                setPadding(dp(16),dp(12),dp(16),dp(12))
            }
        }
        addView(box,LinearLayout.LayoutParams(-1,-2).apply { bottomMargin = dp(10) })
        return box
    }
    private fun LinearLayout.row() = box(0,true)
    private fun LinearLayout.label(s:String,size:Int=15,color:Int=ink,bold:Boolean=false,flex:Boolean=false):TextView {
        val t = TextView(context).apply {
            text = s
            textSize = size.toFloat()
            setTextColor(color)
            if(bold) typeface = Typeface.DEFAULT_BOLD
            setPadding(0,dp(5),0,dp(5))
        }
        addView(t,LinearLayout.LayoutParams(if(flex) 0 else -2,-2,if(flex) 1f else 0f))
        return t
    }
    private fun LinearLayout.action(s:String,bg:Int=green,fg:Int=white,run:()->Unit) {
        val t = label(s,14,fg,true,orientation == LinearLayout.HORIZONTAL)
        if(orientation == LinearLayout.VERTICAL) t.layoutParams.width = -1
        t.gravity = Gravity.CENTER
        t.minHeight = dp(48)
        t.background = GradientDrawable().apply { setColor(bg); cornerRadius = dp(14).toFloat() }
        t.setOnClickListener { run() }
        t.isFocusable = true
    }
    private fun LinearLayout.field(s:String,number:Boolean=true,password:Boolean=false) = EditText(context).also {
        it.hint = s
        it.setTextColor(ink)
        it.setHintTextColor(gray)
        it.textSize = 16f
        it.inputType = when {
            number -> InputType.TYPE_CLASS_NUMBER or InputType.TYPE_NUMBER_FLAG_DECIMAL
            password -> InputType.TYPE_CLASS_TEXT or InputType.TYPE_TEXT_VARIATION_PASSWORD
            else -> InputType.TYPE_CLASS_TEXT
        }
        it.isSingleLine = true
        it.minHeight = dp(54)
        addView(it,LinearLayout.LayoutParams(-1,-2).apply { bottomMargin = dp(10) })
    }
    private fun note(s:String) = Toast.makeText(this,s,Toast.LENGTH_LONG).show()
    private fun logout() {
        user = ""
        month = Calendar.getInstance()
        auth()
    }
    private fun hash(pass:String,salt:String):String {
        val algo = if(salt.startsWith("v2.")) "PBKDF2WithHmacSHA256" else "PBKDF2WithHmacSHA1"
        val spec = PBEKeySpec(pass.toCharArray(),Base64.decode(salt.substringAfter("."),0),120000,256)
        return Base64.encodeToString(SecretKeyFactory.getInstance(algo).generateSecret(spec).encoded,Base64.NO_WRAP)
    }
    private fun auth(register:Boolean=false) {
        screen()
        body.box(ink).apply {
            label("◈   CAPITAL GUIDE",16,mint,true)
            label("Your money,\nmonth by month.",32,white,true)
            label("Track spending, plan a budget and explore investments.",16,mint)
        }
        body.box().apply {
            label(if(register) "Create account" else "Welcome back",23,ink,true)
            label("Accounts and records stay on this device.",14,gray)
            val name = field("Username",false)
            val pass = field("Password • 8+ characters",false,true)
            val message = label("",14,red)
            var busy = false
            action(if(register) "Register" else "Sign in") {
                if(busy) return@action
                val id = name.text.toString().trim().lowercase(Locale.ROOT)
                val pw = pass.text.toString()
                val saved = prefs.getString("auth/$id",null)
                when {
                    !id.matches(Regex("[a-z0-9_]{3,24}")) -> message.text = "Use 3–24 letters, numbers or underscores."
                    pw.length !in 8..128 -> message.text = "Use 8–128 password characters."
                    register && saved != null -> message.text = "Username already taken."
                    !register && saved == null -> message.text = "Create an account first."
                    else -> {
                        busy = true
                        message.text = "Please wait…"
                        Thread {
                            val salt = saved?.substringBefore(":") ?: (if(android.os.Build.VERSION.SDK_INT >= 26) "v2." else "v1.") + Base64.encodeToString(SecureRandom().generateSeed(16),Base64.NO_WRAP)
                            val check = "$salt:" + hash(pw,salt)
                            runOnUiThread {
                                busy = false
                                if(!message.isAttachedToWindow) return@runOnUiThread
                                if(saved != null && !MessageDigest.isEqual(saved.toByteArray(),check.toByteArray())) message.text = "Incorrect password."
                                else {
                                    prefs.edit().putString("auth/$id",check).apply()
                                    user = id
                                    WindowInsetsControllerCompat(window,root).hide(WindowInsetsCompat.Type.ime())
                                    show("Home")
                                }
                            }
                        }.start()
                    }
                }
            }
            action(if(register) "Already registered? Sign in" else "Create account",white,green) { auth(!register) }
        }
        body.action("Explore demo",mint,ink) {
            user = "@demo"
            if(!prefs.contains(key)) {
                val rows = JSONArray()
                listOf("Salary" to 45000,"Housing" to -12000,"Travel" to -1800,"Food" to -3250,"Bills" to -950).forEach {
                    rows.put(entry(it.first,it.second * 100L,"Sample"))
                }
                prefs.edit().putString(key,rows.toString()).putLong("limit/$key",2800000L).apply()
            }
            show("Home")
        }
    }
    private fun entry(group:String,n:Long,desc:String) = JSONObject().put("group",group).put("value",n).put("note",desc)
    private fun save(rows:JSONArray) {
        prefs.edit().putString(key,rows.toString()).apply()
        show(page)
    }
    private fun show(target:String) {
        page = target
        screen()
        body.row().apply {
            label("◈   Capital Guide",21,green,true,true)
            label(if(user=="@demo") "Demo" else user.take(10),13,gray)
            label("   Sign out",14,green,true).apply {
                minHeight = dp(48)
                gravity = Gravity.CENTER
                setOnClickListener { logout() }
            }
        }
        root.box(white,true).apply {
            setPadding(dp(4),dp(6),dp(4),dp(6))
            tabs.forEach { name ->
                action(name,if(name==page) mint else white,ink) { show(name) }
            }
        }
        if(page=="Tools") return tools(false)
        if(page=="Learn") return learn()
        body.row().apply {
            action("‹",white,green) { month.add(Calendar.MONTH,-1); show(page) }
            label("     $period     ",18,ink,true)
            action("›",white,green) { month.add(Calendar.MONTH,1); show(page) }
        }
        val rows = JSONArray(prefs.getString(key,"[]"))
        val items = (0 until rows.length()).map { rows.getJSONObject(it) }
        val amounts = items.map { it.getLong("value") }
        val income = amounts.filter { it>0 }.sum()
        val spent = -amounts.filter { it<0 }.sum()
        val limit = prefs.getLong("limit/$key",0)
        if(page != "Activity") {
            body.box(ink).apply {
                label("MONTHLY BALANCE",12,mint,true)
                label(money(income-spent),34,white,true)
                row().apply {
                    label("↗  Income\n"+money(income),16,mint,true,true)
                    label("↘  Expenses\n"+money(spent),16,white,true,true)
                }
                if(page=="Home") action("＋   Add transaction",mint,ink) { transaction(rows) }
            }
            body.box().apply {
                label("Monthly budget",19,ink,true)
                if(limit>0) {
                    label(money(spent)+" spent of "+money(limit))
                    bar(spent,limit,if(spent>limit) red else green)
                    label(if(spent>limit) money(spent-limit)+" over budget" else money(limit-spent)+" left",15,if(spent>limit) red else green,true)
                }
                action(if(limit>0) "Edit budget" else "Set budget",white,green) {
                    screen()
                    body.box().apply {
                        label("Budget • $period",22,ink,true)
                        val input = field("Monthly limit in ₹")
                        if(limit>0) input.setText(limit.toBigDecimal().movePointLeft(2).toPlainString())
                        action("Save budget") {
                            val n = Finance.amount(input.text.toString()) ?: return@action note("Enter a positive amount with up to two decimals.")
                            prefs.edit().putLong("limit/$key",n).apply()
                            show(page)
                        }
                        action("Cancel",white,green) { show(page) }
                    }
                }
            }
        }
        if(page=="Reports") {
            body.box().apply {
                label("Spending by category",19,ink,true)
                if(spent==0L) label("Add an expense to see the breakdown.")
                groups.map { g -> g to -items.filter { it.getString("group")==g && it.getLong("value")<0 }.sumOf { it.getLong("value") } }
                    .sortedByDescending { it.second }.filter { it.second>0 }.forEach { (g,v) ->
                        label("$g    "+money(v)+"   •   "+(100.0*v/spent).toInt()+"%")
                        bar(v,spent,green)
                    }
            }
            body.box().apply {
                label("Cash flow",19,ink,true)
                val peak = maxOf(income,spent,1L)
                label("Income   "+money(income))
                bar(income,peak,green)
                label("Expenses   "+money(spent))
                bar(spent,peak,red)
            }
            return
        }
        if(page=="Activity") body.action("＋   Add transaction") { transaction(rows) }
        body.label(if(page=="Home") "Recent activity" else "All transactions",20,ink,true)
        if(items.isEmpty()) body.box().label("No transactions in $period. Add income or an expense to get started.",15,gray)
        items.indices.reversed().take(if(page=="Home") 3 else items.size).forEach { i ->
            val item = items[i]
            val value = amounts[i]
            body.box(white,true).apply {
                val title = item.getString("group")
                val desc = item.getString("note")
                label(title+if(desc.isBlank()) "" else "\n$desc",15,ink,true,true)
                label((if(value>0) "+ " else "− ")+money(kotlin.math.abs(value)),16,if(value>0) green else red,true)
                setOnClickListener {
                    AlertDialog.Builder(context).setTitle("Delete $title entry?")
                        .setMessage("$period • "+money(value)).setNegativeButton("Cancel",null)
                        .setPositiveButton("Delete") { _,_ -> rows.remove(i); save(rows) }.show()
                }
            }
        }
        if(items.isNotEmpty()) body.label("Tap an entry to delete it.",13,gray)
    }

    private fun LinearLayout.bar(n:Long,total:Long,tint:Int) {
        val track = FrameLayout(context).apply { setBackgroundColor(0xffe3eeea.toInt()) }
        addView(track,LinearLayout.LayoutParams(-1,dp(10)).apply { bottomMargin = dp(8) })
        val fill = View(context).apply { setBackgroundColor(tint) }
        track.addView(fill,0,-1)
        track.addOnLayoutChangeListener { _,l,_,r,_,_,_,_,_ ->
            val width = ((r-l)*minOf(1.0,n.toDouble()/total)).toInt()
            if(fill.layoutParams.width!=width) fill.layoutParams = fill.layoutParams.apply { this.width = width }
        }
    }

    private fun transaction(rows:JSONArray) {
        screen()
        body.box().apply {
            label("New transaction",24,ink,true)
            label(period,15,gray)
            val expenseId = View.generateViewId()
            val type = RadioGroup(context).apply {
                orientation = RadioGroup.HORIZONTAL
                listOf("Expense","Income").forEachIndexed { i,s ->
                    addView(RadioButton(context).apply {
                        id = if(i==0) expenseId else View.generateViewId()
                        text = s
                        setTextColor(ink)
                    })
                }
                check(expenseId)
            }
            addView(type)
            val input = field("Amount in ₹")
            val category = Spinner(context)
            fun choices(list:List<String>) {
                category.adapter = ArrayAdapter(context,android.R.layout.simple_spinner_dropdown_item,list)
            }
            choices(groups)
            type.setOnCheckedChangeListener { _,id -> choices(if(id==expenseId) groups else listOf("Salary","Freelance","Interest","Other")) }
            addView(category,LinearLayout.LayoutParams(-1,dp(54)))
            val desc = field("Note (optional)",false)
            action("Save transaction") {
                val n = Finance.amount(input.text.toString()) ?: return@action note("Enter a positive amount with up to two decimals.")
                rows.put(entry(category.selectedItem.toString(),if(type.checkedRadioButtonId==expenseId) -n else n,desc.text.toString().trim().take(80)))
                save(rows)
            }
            action("Cancel",white,green) { show(page) }
        }
    }
    private fun tools(loan:Boolean) {
        body.label("Calculators",26,ink,true)
        body.row().apply {
            action("SIP",if(!loan) green else white,if(!loan) white else ink) { show("Tools") }
            action("Loan EMI",if(loan) green else white,if(loan) white else ink) {
                show("Tools")
                body.removeViews(1,body.childCount-1)
                tools(true)
            }
        }
        body.box().apply {
            label(if(loan) "Monthly instalment" else "Investment value",20,ink,true)
            val amount = field(if(loan) "Loan amount in ₹" else "Monthly deposit in ₹")
            val rate = field(if(loan) "Annual interest (%)" else "Assumed annual return (%)")
            val term = field("Duration in months")
            val result = label("",17,green,true)
            action("Calculate") {
                val p = Finance.amount(amount.text.toString())?.div(100.0)
                val r = rate.text.toString().toDoubleOrNull()
                val m = term.text.toString().toIntOrNull()
                if(p==null || r==null || r !in 0.0..100.0 || m==null || m !in 1..600) {
                    result.text = "Enter a positive amount, 0–100% and 1–600 whole months."
                    return@action
                }
                val answer = Finance.estimate(loan,p,r,m)
                fun fmt(v:Double) = "₹"+String.format(Locale.US,"%,.2f",v)
                result.text = if(loan) "EMI   "+fmt(answer)+"\nTotal interest   "+fmt(answer*m-p)
                    else "Estimated value   "+fmt(answer)+"\nInvested   "+fmt(p*m)+"\nEstimated gain   "+fmt(answer-p*m)
            }
            label(if(loan) "Fixed rate with payments at month end. Excludes fees." else "Deposits at the start of each month. Constant monthly growth assumed. Actual returns vary. Excludes fees and taxes.",14,gray)
        }
    }
    private fun learn() {
        body.label("Investment basics",26,ink,true)
        body.label("Educational examples only. Returns and risks vary.",14,gray)
        listOf(
            "Stocks" to "A share represents part ownership of a company. Its price can fall even if the wider market rises. Consider how much of your portfolio depends on one company.",
            "Mutual funds" to "A fund pools money to buy a portfolio. Compare its holdings, risk level and annual expenses. A fund focused on one sector can still be highly concentrated.",
            "Systematic investment plans" to "A SIP schedules regular investments in a fund. With ₹1,000 you buy 50 units at ₹20 or 40 units at ₹25. Investing regularly does not guarantee a profit.",
            "Fixed deposits" to "A bank deposit earns interest over an agreed term. Check the maturity date and early withdrawal conditions before locking away money.",
            "Diversification" to "Spreading money across different assets can reduce the impact of one investment falling. It cannot eliminate market risk."
        ).forEach { (title,desc) -> body.box().apply {
            label(title,19,green,true)
            label(desc)
        } }
        body.action("SEBI investor education ↗") {
            try { startActivity(Intent(Intent.ACTION_VIEW,android.net.Uri.parse("https://investor.sebi.gov.in/"))) }
            catch(_:ActivityNotFoundException) { note("Visit investor.sebi.gov.in in a browser.") }
        }
    }
}
