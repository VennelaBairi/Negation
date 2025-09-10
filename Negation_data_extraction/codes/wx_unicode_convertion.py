import requests 
 
def convert_text(input_text, src_encoding, tgt_encoding, lang): 
    """ 
    Function to convert text using the specified API. 
     
    Parameters: 
        input_text (str): The text to convert. 
        src_encoding (str): Source encoding (default is 'utf'). 
        tgt_encoding (str): Target encoding (default is 'wx'). 
        lang (str): Language code (default is 'hin'). 
         
    Returns: 
        dict: A dictionary containing the API response with input and output text. 
    """ 
    # API endpoint 
    url = "https://plural.iiit.ac.in/convertorAPI" 
     
    # Headers 
    headers = {"Content-Type": "application/json"} 
     
    # Payload 
    payload = { 
        "format": "text", 
        "src_encoding": src_encoding, 
        "tgt_encoding": tgt_encoding, 
        "lang": lang, 
        "input_text": input_text 
    } 
     
    try: 
        # Make the POST request 
        response = requests.post(url, headers=headers, json=payload) 
         
        # Check for successful request 
        if response.status_code == 200: 
            return response.json() 
        else: 
            return {"error": f"API request failed with status code {response.status_code}"} 
     
    except requests.exceptions.RequestException as e: 
        return {"error": str(e)} 
 
# Example usage 
if __name__ == "__main__": 
    input_text = "నేను తెలుగును మాతృభాషగా మాట్లాడుతున్నాను." 
    result = convert_text(input_text,src_encoding="utf", tgt_encoding="wx", lang="tel") 
     
    if "error" not in result: 
        print("Input Text:", result.get("input_text")) 
        print("Output Text:", result.get("output")) 
    else: 
        print("Error:", result["error"]) 
