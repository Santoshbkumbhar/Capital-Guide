package com.example.capital_guide

import org.junit.Assert.*
import org.junit.Test

class FinanceTest {
    @Test fun amountValidation() {
        assertEquals(1001L,Finance.amount("10.01"))
        listOf("","0","-1","1.999","NaN","1000000000").forEach { assertNull(Finance.amount(it)) }
    }
    @Test fun emi() {
        assertEquals(1000.0,Finance.estimate(true,12000.0,0.0,12),0.001)
        assertEquals(8884.88,Finance.estimate(true,100000.0,12.0,12),0.01)
    }
    @Test fun sip() {
        assertEquals(12000.0,Finance.estimate(false,1000.0,0.0,12),0.001)
        assertEquals(2030.1,Finance.estimate(false,1000.0,12.0,2),0.001)
    }
}
