package com.krogerqa.oneppc.nonposh.epc;

import com.intuit.karate.Results;
import com.intuit.karate.Runner;
import com.krogerqa.karatecentral.reportportal.karate.ReportportalHook;
import com.krogerqa.karatecentral.reportportal.utils.LogHelper;
import com.krogerqa.karatecentral.utilities.BaseTestRunner;
import org.junit.jupiter.api.Assertions;
import org.junit.jupiter.api.Test;
import org.slf4j.Logger;

public class EpcTestRunner extends BaseTestRunner {
    public static int threadCount = 4;// 0/1 - Sequential Execution
    private static final Logger log = LogHelper.getLogger();

    @Test
    public void runFeatures() {
        Results results = Runner.path("classpath:/com/krogerqa/oneppc/nonposh/epc/features/")
                .hook(new ReportportalHook())
                .outputJunitXml(true)
                .outputHtmlReport(false)
                .outputCucumberJson(true)
                .tags("@regression1", "~@maintenance")
                .parallel(threadCount);
        Assertions.assertTrue((results.getFailCount() == 0), results.getErrorMessages());
    }
}
