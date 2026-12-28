package com.example.capital_guide

import androidx.test.core.app.ActivityScenario
import androidx.test.espresso.Espresso.onView
import androidx.test.espresso.action.ViewActions.*
import androidx.test.espresso.assertion.ViewAssertions.matches
import androidx.test.espresso.matcher.ViewMatchers.*
import org.hamcrest.CoreMatchers.containsString
import org.junit.Test

class GuideTest {
    private fun tap(text:String) = onView(withText(text)).perform(click())
    private fun enter(hint:String,value:String) = onView(withHint(hint)).perform(replaceText(value),closeSoftKeyboard())
    private fun see(text:String) = onView(withText(containsString(text))).check(matches(isDisplayed()))
    @Test fun demo() {
        ActivityScenario.launch(MainActivity::class.java).use {
            tap("Explore demo")
            see("MONTHLY BALANCE")
            tap("Reports")
            see("Spending by category")
            tap("Learn")
            see("Investment basics")
            tap("Tools")
            tap("Loan EMI")
            enter("Loan amount in ₹","12000")
            enter("Annual interest (%)","0")
            enter("Duration in months","12")
            tap("Calculate")
            see("EMI   ₹1,000.00")
        }
    }
    @Test fun account() {
        ActivityScenario.launch(MainActivity::class.java).use {
            val user = "qa"+System.currentTimeMillis()
            fun credentials() {
                enter("Username",user)
                enter("Password • 8+ characters","test-only")
            }
            tap("Create account")
            credentials()
            tap("Register")
            Thread.sleep(2200)
            tap("Set budget")
            enter("Monthly limit in ₹","400")
            tap("Save budget")
            tap("＋   Add transaction")
            enter("Amount in ₹","150.50")
            tap("Save transaction")
            see("249.5 left")
            tap("   Sign out")
            credentials()
            tap("Sign in")
            Thread.sleep(2200)
            see("249.5 left")
            tap("Activity")
            tap("Food")
            tap("Delete")
            see("No transactions")
        }
    }
}
