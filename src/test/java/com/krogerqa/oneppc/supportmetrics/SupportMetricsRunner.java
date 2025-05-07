package com.krogerqa.oneppc.supportmetrics;

import com.intuit.karate.Results;
import com.intuit.karate.Runner;
import com.krogerqa.karatecentral.utilities.BaseTestRunner;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;

public class SupportMetricsRunner extends BaseTestRunner {
    public static int threadCount = 4; // 0/1 - Sequential Execution

    @Test
    public void runFeatures() {
         Results results = Runner.path("classpath:/com/krogerqa/oneppc/supportmetrics/features/")
                .outputJunitXml(true)
                .outputHtmlReport(false)
                .outputCucumberJson(true)
                .tags("@regression", "~@maintenance")
                .parallel(threadCount);
        assertEquals(0, results.getFailCount(), results.getErrorMessages());
    }
}
