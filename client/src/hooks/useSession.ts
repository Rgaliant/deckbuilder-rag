import { useState, useEffect } from "react";
import { api } from "../api/endpoints";
import { storage } from "../utils/localStorage";
import type { ChatMessage, DeckResponse, ValidationResult } from "../types/api";

interface SessionState {
  sessionId: string | null;
  messages: ChatMessage[];
  isLoading: boolean;
  error: string | null;
}

export function useSession(apiKey: string | null) {
  const [state, setState] = useState<SessionState>({
    sessionId: null,
    messages: [],
    isLoading: true,
    error: null,
  });
  const [currentDeck, setCurrentDeck] = useState<DeckResponse | null>(null);
  const [validation, setValidation] = useState<ValidationResult | null>(null);

  const initSession = async (forceNew = false) => {
    setState((s) => ({ ...s, isLoading: true, error: null }));
    try {
      let sessionId = forceNew ? null : storage.getSessionId();

      if (sessionId) {
        try {
          const msgs = await api.getMessages(sessionId);
          setState({ sessionId, messages: msgs, isLoading: false, error: null });
          return;
        } catch (e: any) {
          if (e.status === 404) {
            storage.clearSession();
            sessionId = null;
          } else {
            throw e;
          }
        }
      }

      const session = await api.createSession();
      storage.setSessionId(session.id);
      setState({ sessionId: session.id, messages: [], isLoading: false, error: null });
    } catch (e: any) {
      setState((s) => ({
        ...s,
        isLoading: false,
        error: e.message ?? "Failed to initialize session",
      }));
    }
  };

  useEffect(() => {
    if (apiKey) initSession();
  }, [apiKey]);

  const sendMessage = async (text: string) => {
    if (!state.sessionId || state.isLoading || !apiKey) return;

    const optimistic: ChatMessage = {
      id: `temp-${Date.now()}`,
      role: "user",
      content: text,
      tokens_used: null,
      latency_ms: null,
      created_at: new Date().toISOString(),
    };

    setState((s) => ({
      ...s,
      isLoading: true,
      messages: [...s.messages, optimistic],
    }));

    try {
      const res = await api.sendMessage(state.sessionId, text, apiKey);

      setState((s) => ({
        ...s,
        isLoading: false,
        messages: [
          ...s.messages.filter((m) => m.id !== optimistic.id),
          res.message.role === "user" ? res.message : optimistic,
          { ...res.message, role: "assistant" as const },
        ],
      }));

      if (res.deck) setCurrentDeck(res.deck);
      if (res.validation) setValidation(res.validation);
    } catch (e: any) {
      const errMsg: ChatMessage = {
        id: `err-${Date.now()}`,
        role: "system",
        content: `Error: ${e.message ?? "Something went wrong"}`,
        tokens_used: null,
        latency_ms: null,
        created_at: new Date().toISOString(),
      };
      setState((s) => ({
        ...s,
        isLoading: false,
        messages: [...s.messages.filter((m) => m.id !== optimistic.id), errMsg],
      }));
    }
  };

  const newSession = () => {
    storage.clearSession();
    setCurrentDeck(null);
    setValidation(null);
    initSession(true);
  };

  return {
    ...state,
    currentDeck,
    validation,
    sendMessage,
    newSession,
  };
}
