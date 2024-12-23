package com.krogerqa.oneppc.regional.regular;

import com.intuit.karate.Results;
import com.intuit.karate.Runner;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;

public class RegionalRegularRunner {
    public static int threadCount = 1;
    @Test
    public void runFeatures() {
        Results results = Runner.path("classpath:/com/krogerqa/oneppc/regional/regular/features/")
                .outputJunitXml(true)
                .outputHtmlReport(false)
                .outputCucumberJson(true)
                .tags("@regression", "~@maintenance")
                .parallel(threadCount);
        assertEquals(0, results.getFailCount(), results.getErrorMessages());
    }
}
