"""The panel table, and the paths it is read against.

Split out of store_frames.py so the set check can read it without an imaging library: CI
failed on `No module named PIL` when the check imported the compositor, and a check that
needs Pillow installed to read a list of names is a check that will not run where it
matters. Nothing here imports anything.
"""
import os

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CAPTURES = os.path.join(ROOT, "test", "frames")

FRAMES = [
    # home
    ("en_home", "Your mission: pass\nthe ASVAB", "en-US", "en"),
    # a question from another station: en_other0 and en_other1 are not briefings,
    # they are the first question of Word Knowledge and of General Science, so the
    # caption names the station the picture is actually in
    ("en_other0_answered", "Word Knowledge,\none of 9 stations", "en-US", "en"),
    # a question: large stem, four plates
    ("en_question", "Large text, four\nclear answers", "en-US", "en"),
    ("en_question2", "One question at\na time", "en-US", "en"),
    # the answered state: the explanation
    ("en_answer", "Every answer\nexplained", "en-US", "en"),
    ("en_other1_answered", "General Science,\nanother station", "en-US", "en"),
    ("en_question3", "1104 questions\nacross 9 sections", "en-US", "en"),
    ("ar_home", "مهمتك: اجتياز\nاختبار ASVAB", "ar", "ar"),
    ("ar_question", "نص كبير وأربعة\nخيارات واضحة", "ar", "ar"),
    ("ar_question2", "سؤال واحد\nفي كل مرة", "ar", "ar"),
    ("ar_answer", "كل إجابة\nمشروحة", "ar", "ar"),
    ("ar_question3", "1104 سؤالًا\nفي 9 أقسام", "ar", "ar"),
    ("ar_other0_answered", "معرفة الكلمات،\nواحدة من 9 محطات", "ar", "ar"),
    ("ar_other1_answered", "العلوم العامة،\nمحطة أخرى", "ar", "ar"),
    ("es_home", "Tu misión: aprobar\nel ASVAB", "es-419", "es"),
    ("es_question", "Texto grande,\ncuatro opciones", "es-419", "es"),
    ("es_answer", "Cada respuesta\nexplicada", "es-419", "es"),
    ("es_question2", "Una pregunta\na la vez", "es-419", "es"),
    ("es_question3", "1104 preguntas\nen 9 secciones", "es-419", "es"),
    ("es_other0_answered", "Conocimiento de palabras,\nuna de 9 estaciones", "es-419", "es"),
    ("es_other1_answered", "Ciencias generales,\notra estación", "es-419", "es"),
]
