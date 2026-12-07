# ML Kit: el plugin menciona reconocedores de otros alfabetos que esta app no usa.
# Sin estas reglas, R8 corta la build release con "Missing classes detected".
-dontwarn com.google.mlkit.vision.text.chinese.**
-dontwarn com.google.mlkit.vision.text.devanagari.**
-dontwarn com.google.mlkit.vision.text.japanese.**
-dontwarn com.google.mlkit.vision.text.korean.**
-keep class com.yapetracker.notif.** { *; }
