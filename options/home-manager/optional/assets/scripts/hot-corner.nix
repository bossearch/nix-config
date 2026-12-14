{
  config,
  hosts,
  lib,
  pkgs,
  ...
}: let
  hot-corner = pkgs.stdenv.mkDerivation {
    pname = "hot-corner";
    version = "0.1.0";
    nativeBuildInputs = [
      pkgs.pkg-config
      pkgs.wrapGAppsHook3
    ];
    buildInputs = [
      pkgs.gtk3
      pkgs.gtk-layer-shell
    ];

    dontUnpack = true;
    dontConfigure = true;

    buildPhase = ''
      runHook preBuild
      cat > hot-corner.c <<'EOF'
        #include <gtk/gtk.h>
        #include <gtk-layer-shell/gtk-layer-shell.h>

        #ifndef BASH_PATH
        #define BASH_PATH "@bash@"
        #endif

        static const char *DEFAULT_LEFT_SCRIPT = ".config/hypr/scripts/quit.sh";
        static const char *DEFAULT_RIGHT_SCRIPT = ".config/waybar/scripts/utility/magnifier.sh";

        static void run_shell_command(const char *shell_command)
        {
        if (shell_command == NULL || shell_command[0] == '\0')
        return;

        char *argv0 = g_strdup(BASH_PATH);
        char *argv1 = g_strdup("-c");
        char *argv2 = g_strdup(shell_command);
        char *argv[] = { argv0, argv1, argv2, NULL };

        GError *error = NULL;

        if (!g_spawn_async(NULL, argv, NULL, G_SPAWN_DEFAULT, NULL, NULL, NULL, &error)) {
        g_warning("hot-corner: failed to run shell command '%s': %s",
        shell_command,
        error ? error->message : "unknown error");
        g_clear_error(&error);
        }

        g_free(argv0);
        g_free(argv1);
        g_free(argv2);
        }

        static void run_script(const char *relative_script)
        {
        const char *home = g_get_home_dir();
        char *script = g_build_filename(home, relative_script, NULL);
        char *script_for_shell = g_shell_quote(script);

        run_shell_command(script_for_shell);

        g_free(script_for_shell);
        g_free(script);
        }

        static void run_left_command(void)
        {
        const char *env = g_getenv("HOT_CORNER_LEFT_CMD");

        if (env != NULL && env[0] != '\0')
        run_shell_command(env);
        else
        run_script(DEFAULT_LEFT_SCRIPT);
        }

        static void run_right_command(void)
        {
        const char *env = g_getenv("HOT_CORNER_RIGHT_CMD");

        if (env != NULL && env[0] != '\0')
        run_shell_command(env);
        else
        run_script(DEFAULT_RIGHT_SCRIPT);
        }

        static gboolean on_button_press(GtkWidget *widget, GdkEventButton *event, gpointer user_data)
        {
        (void)widget;
        (void)user_data;

        if (event->button == GDK_BUTTON_PRIMARY) {
        run_left_command();
        return TRUE;
        }

        if (event->button == GDK_BUTTON_SECONDARY) {
        run_right_command();
        return TRUE;
        }

        return FALSE;
        }

        static gboolean on_enter_notify(GtkWidget *widget, GdkEventCrossing *event, gpointer user_data)
        {
        (void)event;
        (void)user_data;

        GtkStyleContext *context = gtk_widget_get_style_context(widget);
        gtk_style_context_add_class(context, "hot");
        gtk_widget_queue_draw(widget);

        return FALSE;
        }

        static gboolean on_leave_notify(GtkWidget *widget, GdkEventCrossing *event, gpointer user_data)
        {
        (void)event;
        (void)user_data;

        GtkStyleContext *context = gtk_widget_get_style_context(widget);
        gtk_style_context_remove_class(context, "hot");
        gtk_widget_queue_draw(widget);

        return FALSE;
        }

        static void set_pointer_cursor(GtkWidget *widget)
        {
        GdkWindow *window = gtk_widget_get_window(widget);

        if (window == NULL)
        return;

        GdkDisplay *display = gdk_window_get_display(window);
        GdkCursor *cursor = gdk_cursor_new_from_name(display, "pointer");

        if (cursor == NULL)
        cursor = gdk_cursor_new_for_display(display, GDK_LEFT_PTR);

        if (cursor != NULL) {
        gdk_window_set_cursor(window, cursor);
        g_object_unref(cursor);
        }
        }

        static void on_box_realize(GtkWidget *widget, gpointer user_data)
        {
        (void)user_data;
        set_pointer_cursor(widget);
        }

        static gboolean on_window_draw(GtkWidget *widget, cairo_t *cr, gpointer user_data)
        {
        GtkWidget *child = GTK_WIDGET(user_data);

        /*
        * Paint the window itself fully transparent.
        * This helps on some compositors where CSS transparency alone
        * can leave a black background.
        */
        cairo_save(cr);
        cairo_set_operator(cr, CAIRO_OPERATOR_SOURCE);
        cairo_set_source_rgba(cr, 0.0, 0.0, 0.0, 0.0);
        cairo_paint(cr);
        cairo_restore(cr);

        if (child != NULL && gtk_widget_get_visible(child))
        gtk_container_propagate_draw(GTK_CONTAINER(widget), child, cr);

        return TRUE;
        }

        int main(int argc, char *argv[])
        {
        if (!gtk_init_check(&argc, &argv)) {
        g_printerr("hot-corner: failed to initialize GTK\n");
        return 1;
        }

        GtkWidget *window = gtk_window_new(GTK_WINDOW_TOPLEVEL);

        gtk_layer_init_for_window(GTK_WINDOW(window));
        gtk_layer_set_layer(GTK_WINDOW(window), GTK_LAYER_SHELL_LAYER_OVERLAY);
        gtk_layer_set_exclusive_zone(GTK_WINDOW(window), -1);

        gtk_layer_set_anchor(GTK_WINDOW(window), GTK_LAYER_SHELL_EDGE_TOP, TRUE);
        gtk_layer_set_anchor(GTK_WINDOW(window), GTK_LAYER_SHELL_EDGE_RIGHT, TRUE);

        gtk_layer_set_namespace(GTK_WINDOW(window), "hot-corner");

        GdkScreen *screen = gtk_widget_get_screen(window);
        GdkVisual *visual = gdk_screen_get_rgba_visual(screen);

        if (visual != NULL)
        gtk_widget_set_visual(window, visual);

        gtk_widget_set_app_paintable(window, TRUE);
        gtk_window_set_decorated(GTK_WINDOW(window), FALSE);
        gtk_window_set_resizable(GTK_WINDOW(window), FALSE);
        gtk_widget_set_size_request(window, 8, 8);

        static const char *css =
        "window {\n"
        "    background-color: transparent;\n"
        "}\n"
        "\n"
        "#corner-box {\n"
        "    background-color: transparent;\n"
        "    transition: background-color 0.15s ease-in-out;\n"
        "}\n"
        "\n"
        "#corner-box.hot {\n"
        "    background-color: #${config.colorScheme.palette.base00};\n"
        "}\n";

        GtkCssProvider *provider = gtk_css_provider_new();
        GError *css_error = NULL;

        gtk_css_provider_load_from_data(provider, css, -1, &css_error);

        if (css_error != NULL) {
        g_warning("hot-corner: failed to load CSS: %s", css_error->message);
        g_clear_error(&css_error);
        }

        gtk_style_context_add_provider_for_screen(
        screen,
        GTK_STYLE_PROVIDER(provider),
        GTK_STYLE_PROVIDER_PRIORITY_APPLICATION
        );

        GtkWidget *box = gtk_event_box_new();

        gtk_widget_set_name(box, "corner-box");
        gtk_event_box_set_visible_window(GTK_EVENT_BOX(box), TRUE);
        gtk_widget_set_size_request(box, 8, 8);

        gtk_widget_add_events(
        box,
        GDK_BUTTON_PRESS_MASK |
        GDK_ENTER_NOTIFY_MASK |
        GDK_LEAVE_NOTIFY_MASK
        );

        g_signal_connect(box, "button-press-event", G_CALLBACK(on_button_press), NULL);
        g_signal_connect(box, "enter-notify-event", G_CALLBACK(on_enter_notify), NULL);
        g_signal_connect(box, "leave-notify-event", G_CALLBACK(on_leave_notify), NULL);
        g_signal_connect(box, "realize", G_CALLBACK(on_box_realize), NULL);

        g_signal_connect(window, "draw", G_CALLBACK(on_window_draw), box);

        gtk_container_add(GTK_CONTAINER(window), box);
        gtk_widget_show_all(window);

        gtk_main();

        return 0;
        }
      EOF
      substituteInPlace hot-corner.c \
      --replace '@bash@' "${pkgs.bash}/bin/bash"

      $CC -O2 -Wall -Wextra -Wno-unused-parameter \
      -o hot-corner hot-corner.c \
      $(pkg-config --cflags --libs gtk+-3.0 gtk-layer-shell-0)

      runHook postBuild
    '';

    installPhase = ''
      runHook preInstall
      install -Dm755 hot-corner $out/bin/hot-corner
      runHook postInstall
    '';

    meta = {
      description = "Tiny GTK hot corner using gtk-layer-shell";
      platforms = lib.platforms.linux;
    };
  };
in {
  home = lib.mkIf hosts.gui.enable {
    packages = [hot-corner];
  };
}
