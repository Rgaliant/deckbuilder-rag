export interface ChatSession {
  id: string;
  status: string;
  last_activity_at: string;
  created_at: string;
}

export interface ChatMessage {
  id: string;
  role: "user" | "assistant" | "system";
  content: string;
  tokens_used: number | null;
  latency_ms: number | null;
  created_at: string;
}

export interface CardMinimal {
  id: string;
  scryfall_id: string;
  name: string;
  mana_cost: string | null;
  type_line: string;
  color_identity: string[];
  rarity: string;
  image_url: string | null;
  price_usd: string | null;
  scryfall_uri: string | null;
}

export interface DeckExplanation {
  strategy_notes?: string;
  mulligan_guide?: string;
  bracket_tips?: string;
  key_synergies?: string[];
}

export interface DeckResponse {
  commander: CardMinimal | null;
  cards: CardMinimal[];
  categories: Record<string, string[]>; // category_name → card names
  explanation: DeckExplanation;
}

export interface ValidationResult {
  valid: boolean;
  errors: string[];
  warnings: string[];
}

export interface MessageResponse {
  message: ChatMessage;
  deck: DeckResponse | null;
  validation: ValidationResult;
  token_usage: {
    total_input: number;
    total_output: number;
    cost_usd?: number;
  };
}

export interface GenerationRequest {
  id: string;
  idempotency_key: string;
  status: "pending" | "processing" | "completed" | "failed";
  error_message: string | null;
  started_at: string | null;
  completed_at: string | null;
  poll_url: string;
  deck_id: string | null;
}

export interface ApiError {
  status: number;
  message: string;
}
