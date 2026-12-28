package com.example.capital_guide

import kotlin.math.*

object Finance {
    fun amount(text: String): Long? {
        if (!Regex("""[0-9]{1,9}(\.[0-9]{1,2})?""").matches(text)) return null
        return text.toBigDecimal().movePointRight(2).longValueExact().takeIf { it > 0 }
    }

    fun estimate(loan: Boolean, principal: Double, annual: Double, months: Int): Double {
        require(principal > 0 && annual in 0.0..100.0 && months in 1..600)
        val r = annual / 1200
        if (r == 0.0) return if (loan) principal / months else principal * months
        val growth = expm1(months * ln1p(r))
        return if (loan) principal * r * (1 + growth) / growth else principal * growth / r * (1 + r)
    }
}
