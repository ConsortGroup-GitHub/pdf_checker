from RPA.PDF import PDF
from robot.api.deco import keyword

class PDFKeywordsRPA:
    ROBOT_LIBRARY_SCOPE = 'GLOBAL'
    
    def __init__(self):
        self.pdf = PDF()
    
    @keyword("Extract Text From Page")
    def extract_text_from_page(self, pdf_path, page_number):
        # Conversion sécurisée du numéro de page
        page_number = int(page_number)
        
        # RPA.PDF utilise une numérotation à partir de 1
        try:
            # Get text from specific page (RPA.PDF uses 1-based indexing)
            text_dict = self.pdf.get_text_from_pdf(pdf_path, pages=page_number)
            
            # text_dict contient {page_number: text}
            if page_number not in text_dict or not text_dict[page_number]:
                return ""
            
            raw_text = text_dict[page_number]
            
        except Exception as e:
            # Si la page n'existe pas ou autre erreur
            try:
                all_text = self.pdf.get_text_from_pdf(pdf_path)
                num_pages = len(all_text)
                if page_number < 1 or page_number > num_pages:
                    raise ValueError(f"Page {page_number} est hors limites (1 à {num_pages})")
            except:
                pass
            raise ValueError(f"Erreur lors de l'extraction de la page {page_number}: {str(e)}")

        # 🔧 Nettoyage du texte
        cleaned_text = raw_text.replace("’", "'")       # apostrophe typographique → simple
        cleaned_text = cleaned_text.replace("ﬁ", "fi")  # ligature fi
        cleaned_text = cleaned_text.replace("ﬂ", "fl")  # ligature fl
        cleaned_text = cleaned_text.replace("օ", "")    # symbole arménien (bullet points spéciaux)
        cleaned_text = cleaned_text.replace("–", "-")   # tiret moyen → trait d'union
        cleaned_text = cleaned_text.replace("—", "-")   # tiret long → trait d'union
        cleaned_text = cleaned_text.replace("‐", "-")   # tiret insécable → trait d'union
        cleaned_text = " ".join(cleaned_text.split())   # suppression des sauts de ligne et espaces multiples

        return cleaned_text

    @keyword("Text Should Be On Page")
    def text_should_be_on_page(self, pdf_path, page_number, expected_text):
        text = self.extract_text_from_page(pdf_path, page_number)

        # ✅ Affichage du texte extrait dans la console
        print(f"\n--- Contenu extrait de la page {page_number} ---\n{text}\n--- Fin de page {page_number} ---\n")
        
        # 🔍 DEBUG DÉTAILLÉ
        print(f"\n🔍 DEBUG - Recherche du texte à la page {page_number}")
        print(f"Texte recherché : '{expected_text}'")
        print(f"Longueur texte recherché : {len(expected_text)}")
        print(f"Longueur texte extrait : {len(text)}")
        print(f"Type texte recherché : {type(expected_text)}")
        print(f"Type texte extrait : {type(text)}")
        
        # Chercher le début du texte dans l'extraction
        index = text.find(expected_text[:20]) if len(expected_text) >= 20 else text.find(expected_text)
        print(f"Position trouvée (premiers 20 chars) : {index}")
        
        if index >= 0:
            print(f"Contexte autour : ...{text[max(0, index-20):index+len(expected_text)+20]}...")
        
        print(f"Résultat de la recherche : {expected_text in text}")
        print("--- FIN DEBUG ---\n")
        
        if expected_text not in text:
            raise AssertionError(f"Le texte '{expected_text}' n'a pas été trouvé à la page {page_number}.")

    @keyword("Extract Text From All Pages")
    def extract_text_from_all_pages(self, pdf_path):
        """
        Extrait et nettoie le texte de toutes les pages du PDF.
        Retourne le texte complet du PDF.
        """
        # Extraire tout le texte du PDF
        text_dict = self.pdf.get_text_from_pdf(pdf_path)
        
        full_text = ""
        
        for page_num in sorted(text_dict.keys()):
            raw_text = text_dict[page_num]
            
            if raw_text:
                # 🔧 Nettoyage du texte
                cleaned_text = raw_text.replace("’", "'")
                cleaned_text = cleaned_text.replace("ﬁ", "fi")
                cleaned_text = cleaned_text.replace("ﬂ", "fl")
                cleaned_text = cleaned_text.replace("օ", "")    # symbole arménien (bullet points spéciaux)
                cleaned_text = cleaned_text.replace("–", "-")   # tiret moyen → trait d'union
                cleaned_text = cleaned_text.replace("—", "-")   # tiret long → trait d'union
                cleaned_text = cleaned_text.replace("‐", "-")   # tiret insécable → trait d'union
                cleaned_text = " ".join(cleaned_text.split())
                
                full_text += cleaned_text + " "
        
        return full_text.strip()

    @keyword("Text Should Be In PDF")
    def text_should_be_in_pdf(self, pdf_path, expected_text):
        """
        Vérifie que le texte attendu est présent quelque part dans le PDF.
        Lève une AssertionError si le texte n'est pas trouvé.
        """
        full_text = self.extract_text_from_all_pages(pdf_path)
        
        if expected_text not in full_text:
            raise AssertionError(f"Le texte '{expected_text}' n'a pas été trouvé dans le PDF.")
    
    @keyword("Find Text In PDF")
    def find_text_in_pdf(self, pdf_path, search_text):
        """
        Recherche un texte dans le PDF et retourne la liste des pages où il apparaît.
        Retourne une liste vide si le texte n'est pas trouvé.
        """
        text_dict = self.pdf.get_text_from_pdf(pdf_path)
        
        pages_found = []
        
        for page_num in sorted(text_dict.keys()):
            raw_text = text_dict[page_num]
            
            if raw_text:
                # 🔧 Nettoyage du texte
                cleaned_text = raw_text.replace("'", "'")
                cleaned_text = cleaned_text.replace("ﬁ", "fi")
                cleaned_text = cleaned_text.replace("ﬂ", "fl")
                cleaned_text = " ".join(cleaned_text.split())
                
                if search_text in cleaned_text:
                    pages_found.append(page_num)
        
        return pages_found