const SESSION_KEY = "mtg_session_id";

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
};
