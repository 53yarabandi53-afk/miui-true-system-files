package com.yasovo.systemfileslauncher;

import android.app.Activity;
import android.content.ComponentName;
import android.content.Intent;
import android.os.Bundle;
import android.widget.Toast;

public class MainActivity extends Activity {
    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        openSystemFiles();
    }

    private void openSystemFiles() {
        Intent intent = new Intent(Intent.ACTION_MAIN);
        intent.addCategory(Intent.CATEGORY_LAUNCHER);
        intent.setComponent(new ComponentName(
                "com.google.android.documentsui",
                "com.android.documentsui.LauncherActivity"));
        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);

        try {
            startActivity(intent);
        } catch (RuntimeException error) {
            Toast.makeText(this, R.string.open_failed, Toast.LENGTH_SHORT).show();
        } finally {
            finish();
        }
    }
}
