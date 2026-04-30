--- conda/core/initialize.py.orig
+++ conda/core/initialize.py
@@ -518,12 +518,6 @@
                     "conda_prefix": conda_prefix,
                 },
             }
-        )
-    else:
-        print(
-            "WARNING: Cannot install xonsh wrapper without a python interpreter in prefix: "
-            f"{conda_prefix}",
-            file=sys.stderr,
         )
     plan.append(
         {
@@ -1128,6 +1128,8 @@
     if on_win:
         # no shebang needed on windows
         new_ep_content = ""
     else:
         python_path = join(conda_prefix, get_python_short_path())
+        if not isfile(python_path):
+            python_path = sys.executable
         new_ep_content = generate_shebang_for_entry_point(
             python_path, with_usr_bin_env=True
         )
