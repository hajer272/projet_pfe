import requests
import json

# Identifiants de test (Patient et Admin)
PATIENT_CREDENTIALS = [
    {"email": "hajerpatient@gmail.com", "password": "Admin@1234"},
    {"email": "hajerpatient@gmail.com", "password": "Hajoura123!"}
]

ADMIN_CREDENTIALS = [
    {"email": "hajeradmin@gmail.com", "password": "Admin@1234"},
    {"email": "admin@gmail.com", "password": "admin123"}
]

BASE_URL = "http://localhost:1337/api"

def login(credentials_list):
    for cred in credentials_list:
        try:
            print(f"Tentative de connexion pour : {cred['email']}...")
            r = requests.post(f"{BASE_URL}/auth/local", json={
                "identifier": cred["email"],
                "password": cred["password"]
            })
            if r.status_code == 200:
                print(f"✅ Connexion réussie pour : {cred['email']}")
                return r.json().get("jwt")
        except Exception as e:
            pass
    raise Exception("❌ Échec de la connexion pour tous les identifiants fournis.")

def run_tests():
    print("==========================================")
    print("🧪 DÉBUT DES TESTS DES NOUVEAUX ENDPOINTS (PYTHON)")
    print("==========================================\n")
    
    try:
        # ----------------------------------------------------
        # TEST 1 : MISE A JOUR DU PROFIL PATIENT (PUT /api/auth/profile)
        # ----------------------------------------------------
        print("--- 👤 TEST 1 : MISE À JOUR PROFIL PATIENT ---")
        patient_token = login(PATIENT_CREDENTIALS)
        
        update_payload = {
            "email": "hajerpatient_new@gmail.com",
            "username": "Hajer Patient Modifie",
            "address": "Tunis Centre, Tunisie",
            "phone": "+21655555555"
        }
        
        print("Envoi de la mise à jour du profil...")
        r_update = requests.put(
            f"{BASE_URL}/auth/profile",
            json=update_payload,
            headers={"Authorization": f"Bearer {patient_token}"}
        )
        
        print("Statut HTTP :", r_update.status_code)
        try:
            print("Réponse :", json.dumps(r_update.json(), indent=2, ensure_ascii=False))
        except:
            print("Réponse brute :", r_update.text)
            
        if r_update.status_code == 200:
            print("✅ TEST 1 RÉUSSI : Le profil a été mis à jour.\n")
        else:
            print("❌ TEST 1 ÉCHOUÉ : Impossible de mettre à jour le profil.\n")
            
        # ----------------------------------------------------
        # TEST 2 : RÉCUPÉRATION DES STATISTIQUES ADMINISTRATIVES (GET /api/administrateur/statistiques)
        # ----------------------------------------------------
        print("--- 📊 TEST 2 : STATISTIQUES ADMINISTRATIVES ---")
        admin_token = login(ADMIN_CREDENTIALS)
        
        print("Récupération des statistiques administratives...")
        r_stats = requests.get(
            f"{BASE_URL}/administrateur/statistiques",
            headers={"Authorization": f"Bearer {admin_token}"}
        )
        
        print("Statut HTTP :", r_stats.status_code)
        try:
            print("Réponse :", json.dumps(r_stats.json(), indent=2, ensure_ascii=False))
        except:
            print("Réponse brute :", r_stats.text)
            
        if r_stats.status_code == 200:
            print("✅ TEST 2 RÉUSSI : Les statistiques ont été récupérées avec succès.\n")
        else:
            print("❌ TEST 2 ÉCHOUÉ : Impossible de récupérer les statistiques.\n")
            
    except Exception as e:
        print(f"\n💥 Une erreur est survenue : {str(e)}")
        
    print("==========================================")
    print("🏁 FIN DES TESTS")
    print("==========================================")

if __name__ == "__main__":
    run_tests()
