from PyPDF2 import PdfReader

class PDFKeywords:
    def extract_text_from_page(self, pdf_path, page_number):
        reader = PdfReader(pdf_path)
        num_pages = len(reader.pages)

        # Conversion sécurisée du numéro de page
        page_number = int(page_number)

        if page_number < 1 or page_number > num_pages:
            raise ValueError(f"Page {page_number} est hors limites (1 à {num_pages})")

        raw_text = reader.pages[page_number - 1].extract_text()

        if not raw_text:
            return ""

        # 🔧 Nettoyage du texte
        cleaned_text = raw_text.replace("’", "'")       # apostrophe typographique → simple
        cleaned_text = cleaned_text.replace("ﬁ", "fi")  # ligature fi
        cleaned_text = cleaned_text.replace("ﬂ", "fl")  # ligature fl (utile aussi)
        cleaned_text = " ".join(cleaned_text.split())   # suppression des sauts de ligne et espaces multiples

        return cleaned_text



    def text_should_be_on_page(self, pdf_path, page_number, expected_text):
        text = self.extract_text_from_page(pdf_path, page_number)

        # ✅ Affichage du texte extrait dans la console
        print(f"\n--- Contenu extrait de la page {page_number} ---\n{text}\n--- Fin de page {page_number} ---\n")

        
        if expected_text not in text:
            raise AssertionError(f"Le texte '{expected_text}' n’a pas été trouvé à la page {page_number}.")
