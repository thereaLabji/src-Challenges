package com.secrip.phantom;

import android.app.Activity;
import android.os.Bundle;
import android.graphics.Typeface;
import android.view.View;
import android.view.inputmethod.InputMethodManager;
import android.content.Context;
import android.widget.Button;
import android.widget.EditText;
import android.widget.LinearLayout;
import android.widget.ScrollView;
import android.widget.TextView;
import java.io.BufferedReader;
import java.io.InputStreamReader;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

public final class MainActivity extends Activity {
    private final ExecutorService worker = Executors.newSingleThreadExecutor();
    private TextView output;
    private EditText command;
    private ScrollView scroll;

    @Override public void onCreate(Bundle state) {
        super.onCreate(state);
        LinearLayout root = new LinearLayout(this);
        root.setOrientation(LinearLayout.VERTICAL);
        root.setPadding(18, 18, 18, 18);
        root.setBackgroundColor(0xFF101018);

        TextView title = new TextView(this);
        title.setText("SECRIP PHANTOM  •  TERMINAL");
        title.setTextColor(0xFFCE9BFF);
        title.setTextSize(20);
        title.setTypeface(Typeface.DEFAULT_BOLD);
        root.addView(title);

        TextView warning = new TextView(this);
        warning.setText("Experimental root terminal. Commands run as root after the Magisk authorization prompt.");
        warning.setTextColor(0xFFFFCC80);
        warning.setPadding(0, 10, 0, 12);
        root.addView(warning);

        scroll = new ScrollView(this);
        output = new TextView(this);
        output.setTextColor(0xFFE8E8F0);
        output.setTextSize(13);
        output.setTypeface(Typeface.MONOSPACE);
        output.setText("PHANTOM 0.1.0-dev\\nTap 'Check root' to begin.\\n");
        output.setPadding(10, 10, 10, 10);
        scroll.addView(output);
        root.addView(scroll, new LinearLayout.LayoutParams(-1, 0, 1));

        command = new EditText(this);
        command.setSingleLine(true);
        command.setTextColor(0xFFFFFFFF);
        command.setHintTextColor(0xFF9999AA);
        command.setHint("Enter a root shell command");
        root.addView(command);

        LinearLayout actions = new LinearLayout(this);
        Button run = new Button(this);
        run.setText("Run command");
        run.setOnClickListener(v -> {
            String cmd = command.getText().toString().trim();
            if (!cmd.isEmpty()) execute(cmd);
            ((InputMethodManager)getSystemService(Context.INPUT_METHOD_SERVICE))
                .hideSoftInputFromWindow(command.getWindowToken(), 0);
        });
        actions.addView(run, new LinearLayout.LayoutParams(0, -2, 1));

        Button rootCheck = new Button(this);
        rootCheck.setText("Check root");
        rootCheck.setOnClickListener(v -> execute("id; getprop ro.product.model; getprop ro.build.version.release"));
        actions.addView(rootCheck, new LinearLayout.LayoutParams(0, -2, 1));
        root.addView(actions);
        setContentView(root);
    }

    private void execute(String cmd) {
        append("\\n$ " + cmd + "\\n");
        worker.execute(() -> {
            StringBuilder result = new StringBuilder();
            try {
                Process p = new ProcessBuilder("su", "-c", cmd).redirectErrorStream(true).start();
                try (BufferedReader reader = new BufferedReader(new InputStreamReader(p.getInputStream()))) {
                    String line;
                    while ((line = reader.readLine()) != null) result.append(line).append('\\n');
                }
                int code = p.waitFor();
                result.append("[exit ").append(code).append("]\\n");
            } catch (Exception e) {
                result.append("ERROR: ").append(e).append('\\n');
            }
            append(result.toString());
        });
    }

    private void append(String text) {
        runOnUiThread(() -> {
            output.append(text);
            scroll.post(() -> scroll.fullScroll(View.FOCUS_DOWN));
        });
    }

    @Override protected void onDestroy() {
        worker.shutdownNow();
        super.onDestroy();
    }
}
