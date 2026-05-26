import requests
import json

def test():
    # 1. Login
    login_url = "http://localhost:1337/api/auth/local"
    login_data = {
        "identifier": "hajerpatient@gmail.com",
        "password": "Hajoura123!"
    }
    
    print("Connexion en cours...")
    r = requests.post(login_url, json=login_data)
    print("Statut login:", r.status_code)
    if r.status_code != 200:
        print("Erreur login:", r.text)
        return
        
    token = r.json().get("jwt")
    print("JWT récupéré:", token[:20] + "...")
    
    # 2. GET myAppointments
    mes_url = "http://localhost:1337/api/rendez-vous/mes"
    headers = {
        "Authorization": f"Bearer {token}"
    }
    
    print("\nAppel de GET /api/rendez-vous/mes...")
    r_mes = requests.get(mes_url, headers=headers)
    print("Statut /mes:", r_mes.status_code)
    print("Réponse /mes:", json.dumps(r_mes.json(), indent=2, ensure_ascii=False))

if __name__ == "__main__":
    test()
