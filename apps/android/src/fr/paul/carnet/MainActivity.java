package fr.paul.carnet;

import android.app.Activity;
import android.os.Bundle;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.webkit.WebViewClient;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.InputStream;

/** Carnet pour Android : un écran qui affiche la page du carnet (assets/index.html). */
public class MainActivity extends Activity {
    private WebView web;

    @Override
    protected void onCreate(Bundle etat) {
        super.onCreate(etat);
        web = new WebView(this);
        WebSettings reglages = web.getSettings();
        reglages.setJavaScriptEnabled(true);
        reglages.setDomStorageEnabled(true); // garde le jeton GitHub entre deux lancements
        web.setWebViewClient(new WebViewClient());
        setContentView(web);
        // Origine https fixe : le jeton reste mémorisé et l'API GitHub accepte les requêtes.
        web.loadDataWithBaseURL("https://carnet.local/", lire("index.html"), "text/html", "utf-8", null);
    }

    // Quand on revient sur l'app, on recharge les notes ajoutées depuis le Mac.
    @Override
    protected void onResume() {
        super.onResume();
        web.evaluateJavascript("window.dispatchEvent(new Event('focus'))", null);
    }

    // Retour : revient à l'onglet précédent avant de quitter.
    @Override
    public void onBackPressed() {
        if (web.canGoBack()) web.goBack();
        else super.onBackPressed();
    }

    private String lire(String nom) {
        try (InputStream in = getAssets().open(nom)) {
            ByteArrayOutputStream out = new ByteArrayOutputStream();
            byte[] tampon = new byte[8192];
            for (int n; (n = in.read(tampon)) > 0; ) out.write(tampon, 0, n);
            return out.toString("UTF-8");
        } catch (IOException e) {
            throw new RuntimeException("index.html manquant dans l'APK", e);
        }
    }
}
