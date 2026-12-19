"use client";

import { useState } from "react";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { createClient } from "@/lib/supabase/client";

export default function LoginPage() {
  const router = useRouter();
  const [busy,setBusy] = useState(false);
  const [error,setError] = useState("");
  async function submit(event: React.FormEvent<HTMLFormElement>) {
    event.preventDefault(); setBusy(true); setError("");
    const form = new FormData(event.currentTarget);
    const supabase = createClient();
    const {error} = await supabase.auth.signInWithPassword({
      email:String(form.get("email")), password:String(form.get("password"))
    });
    setBusy(false);
    if(error){setError("تعذر تسجيل الدخول. تحقق من البريد وكلمة المرور وتأكيد البريد الإلكتروني.");return;}
    router.push("/pending");
  }
  return <main className="auth-shell"><section className="auth-card">
    <Link href="/" className="auth-brand">مداد <small>MEDAD</small></Link>
    <span className="auth-kicker">مرحباً بعودتك</span><h1>تسجيل الدخول</h1>
    <p className="auth-muted">ادخل إلى حسابك لمتابعة رحلتك التعليمية.</p>
    <form onSubmit={submit} className="auth-form">
      <label>البريد الإلكتروني<input name="email" type="email" required placeholder="name@example.com" /></label>
      <label>كلمة المرور<input name="password" type="password" required placeholder="كلمة المرور" /></label>
      <button disabled={busy}>{busy ? "جارٍ الدخول..." : "دخول إلى مداد"}</button>
    </form>
    {error && <p className="auth-error">{error}</p>}
    <p className="auth-foot">ليس لديك حساب؟ <Link href="/register">أنشئ حساباً</Link></p>
  </section></main>;
}
