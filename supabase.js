
const SUPABASE_URL = "https://pwinqzcxvuswxyzxglfw.supabase.co";
const SUPABASE_PUBLISHABLE_KEY = "sb_publishable_WlYf3d-DNU9cxiEQ7smtbw_l_qXYZv2";

window.supabaseClient = null;

if (window.supabase && typeof window.supabase.createClient === "function") {
    window.supabaseClient = window.supabase.createClient(
        SUPABASE_URL,
        SUPABASE_PUBLISHABLE_KEY
    );
} else {
    console.error("Supabase SDK chưa tải được. Hãy kiểm tra kết nối mạng hoặc CDN.");
}