package com.appdeposu.simitkap;

import android.app.Activity;
import android.net.Uri;
import android.os.Build;
import android.os.Bundle;
import android.view.DisplayCutout;
import android.view.View;
import android.view.WindowManager;
import android.webkit.WebResourceRequest;
import android.webkit.WebResourceResponse;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.webkit.WebViewClient;
import android.widget.FrameLayout;

import java.io.IOException;

/** Oyunu uygulamanin icindeki dosyadan acar; internetten sayfa yuklemez. */
public class MainActivity extends Activity {
    private static final String ADRES = "appassets.androidplatform.net";
    private WebView web;

    @Override
    protected void onCreate(Bundle durum) {
        super.onCreate(durum);
        getWindow().addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);
        if (Build.VERSION.SDK_INT >= 28) {
            WindowManager.LayoutParams p = getWindow().getAttributes();
            p.layoutInDisplayCutoutMode = WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_SHORT_EDGES;
            getWindow().setAttributes(p);
        }

        web = new WebView(this);
        WebSettings a = web.getSettings();
        a.setJavaScriptEnabled(true);
        a.setDomStorageEnabled(true);
        a.setMediaPlaybackRequiresUserGesture(false);
        a.setAllowFileAccess(false);
        a.setTextZoom(100);
        web.setOverScrollMode(View.OVER_SCROLL_NEVER);
        web.setWebViewClient(new WebViewClient() {
            @Override
            public WebResourceResponse shouldInterceptRequest(WebView v, WebResourceRequest istek) {
                return dosya(istek.getUrl());
            }

            @Override
            public boolean shouldOverrideUrlLoading(WebView v, WebResourceRequest istek) {
                return !ADRES.equals(istek.getUrl().getHost());
            }
        });

        FrameLayout kutu = new FrameLayout(this);
        kutu.setBackgroundColor(0xFFFFD23F);
        kutu.addView(web);
        // kamera deligi skorun ustune gelmesin
        kutu.setOnApplyWindowInsetsListener((v, i) -> {
            if (Build.VERSION.SDK_INT >= 28) {
                DisplayCutout c = i.getDisplayCutout();
                v.setPadding(0, c == null ? 0 : c.getSafeInsetTop(), 0, 0);
            }
            return i;
        });
        setContentView(kutu);
        web.loadUrl("https://" + ADRES + "/index.html");
    }

    private WebResourceResponse dosya(Uri u) {
        String ad = u.getLastPathSegment();
        if (!ADRES.equals(u.getHost()) || ad == null) return null;
        String tur = ad.endsWith(".html") ? "text/html" : ad.endsWith(".ttf") ? "font/ttf" : "application/octet-stream";
        try {
            return new WebResourceResponse(tur, ad.endsWith(".html") ? "utf-8" : null, getAssets().open(ad));
        } catch (IOException e) {
            return new WebResourceResponse("text/plain", "utf-8", 404, "Yok", null, null);
        }
    }

    @Override
    public void onWindowFocusChanged(boolean odak) {
        super.onWindowFocusChanged(odak);
        if (odak) tamEkran();
    }

    @SuppressWarnings("deprecation")
    private void tamEkran() {
        getWindow().getDecorView().setSystemUiVisibility(
                View.SYSTEM_UI_FLAG_IMMERSIVE_STICKY | View.SYSTEM_UI_FLAG_FULLSCREEN
                        | View.SYSTEM_UI_FLAG_HIDE_NAVIGATION | View.SYSTEM_UI_FLAG_LAYOUT_STABLE
                        | View.SYSTEM_UI_FLAG_LAYOUT_FULLSCREEN | View.SYSTEM_UI_FLAG_LAYOUT_HIDE_NAVIGATION);
    }

    @Override
    @SuppressWarnings("deprecation")
    public void onBackPressed() {
        web.evaluateJavascript("window.geri?geri():false", s -> {
            if (!"true".equals(s)) finish();
        });
    }

    @Override
    protected void onPause() {
        super.onPause();
        web.onPause();
    }

    @Override
    protected void onResume() {
        super.onResume();
        web.onResume();
    }

    @Override
    protected void onDestroy() {
        web.destroy();
        super.onDestroy();
    }
}
