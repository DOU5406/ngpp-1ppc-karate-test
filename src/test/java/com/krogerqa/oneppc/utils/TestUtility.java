package com.krogerqa.oneppc.utils;

import com.intuit.karate.Logger;

public class TestUtility {

    private static final Logger log = new Logger(TestUtility.class);

    public static void sleep(double seconds)
    {
        try {
            Thread.sleep((long) (seconds * 1000));
        } catch (InterruptedException e) {
            log.error("Thread sleep for seconds. {}", e.getMessage());
        }
    }
}
