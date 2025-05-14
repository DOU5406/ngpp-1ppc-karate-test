package com.krogerqa.oneppc.supportmetrics;

import com.intuit.karate.Results;
import com.intuit.karate.Runner;
import com.intuit.karate.core.FeatureResult;
import com.krogerqa.karatecentral.reportportal.ReportPortalPublisher;
import com.krogerqa.karatecentral.utilities.BaseTestRunner;
import org.junit.jupiter.api.Assertions;
import org.junit.jupiter.api.Test;

public class SupportMetricsRunner extends BaseTestRunner {
    public static int threadCount = 4; // 0/1 - Sequential Execution

    @Test
    public void runFeatures() {
        ReportPortalPublisher reporter = new ReportPortalPublisher();
        reporter.startLaunch();

        Results results = Runner.path("classpath:/com/krogerqa/oneppc/supportmetrics/features/")
                .outputJunitXml(true)
                .outputHtmlReport(true)
                .outputCucumberJson(true)
                .tags("@regression", "~@maintenance")
                .parallel(threadCount);

        generateReport(results.getReportDir());

        Object[] featureResults = results.getFeatureResults().toArray();
        for (Object featureResult : featureResults)
        {
            reporter.startFeature((FeatureResult) featureResult);
            reporter.finishFeature((FeatureResult) featureResult);
        }
        reporter.finishLaunch();
        Assertions.assertTrue((results.getFailCount() == 0), results.getErrorMessages());
    }
}
