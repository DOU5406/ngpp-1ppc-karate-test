package com.krogerqa.oneppc.utils;

import com.intuit.karate.Logger;
import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;
import java.io.*;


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

    public static String getFileArray(String fileName) {
        String delimeter = "\\|";
        String lineData;
        File fileDat = new File ("src/test/java/com/krogerqa/oneppc/supportmetrics/features/basetrailer/"+fileName);
        try {
            BufferedReader read = new BufferedReader(new FileReader(fileDat));
            JSONArray array = new JSONArray();
            read.readLine();
            while((lineData=read.readLine()) != null) {
                String[] row = lineData.split(delimeter);
                JSONObject jsonObj = new JSONObject();

                jsonObj.put("trailer_item_id",row[0]);
                jsonObj.put("base_item_id",row[1]);
                jsonObj.put("modified_ts",DateUtility.parseDateTime(row[2], "yyyy-MM-dd'T'HH:mm:ss.000+0000", "yyyy-MM-dd'T'HH:mm:ss'Z'"));
                array.put(jsonObj);
            }
            log.info(array.toString());
            return array.toString();
        } catch (IOException | JSONException e) {
            log.error("getFileArray failed ", e.getMessage());
        }
        return null;
    }
}
