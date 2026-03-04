package com.krogerqa.oneppc.regional.regular;

import com.intuit.karate.Results;
import com.intuit.karate.Runner;
import com.krogerqa.karatecentral.reportportal.karate.ReportportalHook;
import com.krogerqa.karatecentral.reportportal.utils.LogHelper;
import com.krogerqa.karatecentral.utilities.BaseTestRunner;
import org.junit.jupiter.api.Assertions;
import org.junit.jupiter.api.Test;
import org.slf4j.Logger;

public class RegionalTestRunner extends BaseTestRunner {
    public static int threadCount = 4;// 0/1 - Sequential Execution
    private static final Logger log = LogHelper.getLogger();

    @Test
    public void runFeatures() {
        Results results = Runner.path("classpath:/com/krogerqa/oneppc/regional/regular/features/")
                .hook(new ReportportalHook())
                .outputJunitXml(true)
                .outputHtmlReport(true)
                .outputCucumberJson(true)
                .tags("@regression", "~@maintenance")
                .parallel(threadCount);
        Assertions.assertTrue((results.getFailCount() == 0), results.getErrorMessages());
    }
}
