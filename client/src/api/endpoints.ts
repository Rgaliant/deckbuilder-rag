import { apiFetch } from "./client";
import type {
  ChatSession,
  ChatMessage,
  MessageResponse,
  GenerationRequest,
} from "../types/api";

export const api = {
  createSession(): Promise<ChatSession> {
    return apiFetch("/api/v1/chat_sessions", { method: "POST" });
  },

  getMessages(sessionId: string): Promise<ChatMessage[]> {
    return apiFetch(`/api/v1/chat_sessions/${sessionId}/messages`);
  },

  sendMessage(sessionId: string, message: string, apiKey: string): Promise<MessageResponse> {
    return apiFetch(
      `/api/v1/chat_sessions/${sessionId}/messages`,
      { method: "POST", body: JSON.stringify({ message }) },
      apiKey
    );
  },

  generateDeck(
    params: { commander?: string; bracket?: number; play_styles?: string[] },
    idempotencyKey: string
  ): Promise<GenerationRequest> {
    return apiFetch("/api/v1/decks/generate", {
      method: "POST",
      headers: { "X-Idempotency-Key": idempotencyKey },
      body: JSON.stringify(params),
    });
  },

  pollGeneration(key: string): Promise<GenerationRequest> {
    return apiFetch(`/api/v1/generation_requests/${key}`);
  },
};
