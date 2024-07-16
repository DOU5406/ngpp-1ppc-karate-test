package com.krogerqa.catman;

import com.intuit.karate.Results;
import com.intuit.karate.Runner;
import com.krogerqa.karatecentral.utilities.BaseTestRunner;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertTrue;


public class RegressionTestRunner extends BaseTestRunner
{
    @Test
    public void karateTest()
    {
        Results results = Runner
                        .path("src/test/java/com/krogerqa/1ppc/api/features/")
                        .outputJunitXml(true)
                        .outputCucumberJson(true)
                        .outputHtmlReport(true)
                        .tags("@regression", "~@maintenance")
                        .parallel(1);
        assertTrue(results.getFailCount() == 0, results.getErrorMessages());
    }


}
