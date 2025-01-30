package com.krogerqa.oneppc;

import com.intuit.karate.Results;
import com.intuit.karate.Runner;
import com.krogerqa.karatecentral.utilities.BaseTestRunner;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;

public class AllAppsRunner extends BaseTestRunner {
    public static int threadCount = 4; // 0/1 - Sequential Execution

    @Test
    public void runFeatures() {
        Results results = Runner.path("classpath:/com/krogerqa/oneppc/common/")
                .outputJunitXml(true)
                .outputHtmlReport(true)
                .outputCucumberJson(true)
                .tags("@smoke1", "~@maintenance")
                .parallel(threadCount);
        assertEquals(0, results.getFailCount(), results.getErrorMessages());
    }
}
