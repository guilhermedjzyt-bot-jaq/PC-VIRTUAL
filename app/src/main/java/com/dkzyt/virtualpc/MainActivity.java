package com.dkzyt.virtualpc;

import android.app.Activity;
import android.os.Bundle;
import android.content.Intent;
import android.content.ClipData;
import android.content.ClipboardManager;
import android.content.Context;
import android.graphics.Color;
import android.view.Gravity;
import android.view.View;
import android.widget.*;

public class MainActivity extends Activity {
    private final int bg = Color.rgb(12, 14, 20);
    private final int panel = Color.rgb(25, 29, 40);
    private final int accent = Color.rgb(80, 170, 255);
    private LinearLayout root;

    @Override public void onCreate(Bundle state) {
        super.onCreate(state);
        getWindow().setStatusBarColor(bg);
        getWindow().setNavigationBarColor(bg);
        build();
    }

    private TextView text(String value, int size, int color) {
        TextView t = new TextView(this);
        t.setText(value); t.setTextSize(size); t.setTextColor(color);
        t.setPadding(0, 8, 0, 8);
        return t;
    }

    private void build() {
        ScrollView scroll = new ScrollView(this);
        root = new LinearLayout(this);
        root.setOrientation(LinearLayout.VERTICAL);
        root.setPadding(22, 28, 22, 28);
        root.setBackgroundColor(bg);
        scroll.addView(root);
        setContentView(scroll);

        TextView brand = text("DKZYT", 30, Color.WHITE);
        brand.setGravity(Gravity.CENTER);
        brand.setTypeface(null, 1);
        root.addView(brand);
        TextView subtitle = text("VIRTUAL PC  •  ANDROID EDITION", 12, accent);
        subtitle.setGravity(Gravity.CENTER);
        root.addView(subtitle);

        card("SEU COMPUTADOR VIRTUAL",
             "Desktop Debian ARM64 com XFCE, janelas, barra de tarefas, navegador, terminal e personalização.");
        card("CONFIGURAÇÃO INICIAL",
             "Padrão seguro: 2 GB RAM • 2 vCPUs • disco virtual de 32 GB. Ajuste vm.conf no Termux conforme os limites do aparelho.");
        card("APLICATIVOS",
             "Firefox ESR • Git • Python • Node.js • Docker • VS Code (quando compatível com ARM64) • ferramentas de rede.");
        card("PERSONALIZAÇÃO",
             "No XFCE, clique com o botão direito na área de trabalho → Desktop Settings para trocar o papel de parede, tema e ícones.");

        Button open = button("ABRIR TERMUX");
        open.setOnClickListener(v -> {
            Intent i = getPackageManager().getLaunchIntentForPackage("com.termux");
            if (i != null) startActivity(i);
            else Toast.makeText(this, "Instale o Termux primeiro. Veja o README do projeto.", Toast.LENGTH_LONG).show();
        });
        root.addView(open);

        Button copy = button("COPIAR COMANDO DE INSTALAÇÃO");
        copy.setOnClickListener(v -> {
            String cmd = "pkg update -y && pkg install -y git && git clone https://github.com/SEU_USUARIO/DKZYT-VIRTUAL-PC.git && cd DKZYT-VIRTUAL-PC && chmod +x scripts/*.sh && ./scripts/setup-vm.sh";
            ClipboardManager cm = (ClipboardManager)getSystemService(Context.CLIPBOARD_SERVICE);
            cm.setPrimaryClip(ClipData.newPlainText("DKZYT setup", cmd));
            Toast.makeText(this, "Comando copiado. Substitua SEU_USUARIO pelo usuário do GitHub.", Toast.LENGTH_LONG).show();
        });
        root.addView(copy);

        TextView warning = text("IMPORTANTE: este APK é o painel de controle e instruções. O motor QEMU roda no Termux. Aceleração KVM não está disponível neste fluxo; a emulação TCG pode ser lenta. 64 GB de RAM não são realistas na maioria dos celulares.", 12, Color.LTGRAY);
        warning.setPadding(4, 24, 4, 10);
        root.addView(warning);
    }

    private void card(String title, String body) {
        LinearLayout box = new LinearLayout(this);
        box.setOrientation(LinearLayout.VERTICAL);
        box.setPadding(16, 12, 16, 12);
        box.setBackgroundColor(panel);
        LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(-1, -2);
        lp.setMargins(0, 14, 0, 0);
        box.setLayoutParams(lp);
        TextView h = text(title, 14, accent); h.setTypeface(null, 1);
        box.addView(h);
        box.addView(text(body, 14, Color.WHITE));
        root.addView(box);
    }

    private Button button(String label) {
        Button b = new Button(this);
        b.setText(label);
        b.setTextColor(Color.WHITE);
        b.setBackgroundTintList(android.content.res.ColorStateList.valueOf(accent));
        LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(-1, -2);
        lp.setMargins(0, 16, 0, 0);
        b.setLayoutParams(lp);
        return b;
    }
}
