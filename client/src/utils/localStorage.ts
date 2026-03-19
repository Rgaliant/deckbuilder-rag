const SESSION_KEY = "mtg_session_id";
const API_KEY_KEY = "mtg_api_key";

export const storage = {
  getSessionId(): string | null {
    return localStorage.getItem(SESSION_KEY);
  },
  setSessionId(id: string): void {
    localStorage.setItem(SESSION_KEY, id);
  },
  clearSession(): void {
    localStorage.removeItem(SESSION_KEY);
  },

  getApiKey(): string | null {
    return localStorage.getItem(API_KEY_KEY);
  },
  setApiKey(key: string): void {
    localStorage.setItem(API_KEY_KEY, key);
  },
  clearApiKey(): void {
    localStorage.removeItem(API_KEY_KEY);
  },
};
