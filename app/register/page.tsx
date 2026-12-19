"use client";

import { useState } from "react";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { createClient } from "@/lib/supabase/client";

export default function RegisterPage() {
  const router = useRouter();
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState("");
  const [message, setMessage] = useState("");
  const [role, setRole] = useState("student");
  const [stage, setStage] = useState("middle");
  const [grade, setGrade] = useState("1");

  async function submit(event: React.FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setBusy(true); setError(""); setMessage("");
    const form = new FormData(event.currentTarget);
    const supabase = createClient();
    const { data, error: authError } = await supabase.auth.signUp({
      email: String(form.get("email")),
      password: String(form.get("password")),
      options: { data: {
        full_name: String(form.get("full_name")),
        phone: String(form.get("phone")),
        role,
        stage: role === "student" ? stage : null,
        grade_level: role === "student" ? grade : null,
        school_name: String(form.get("school_name") || "")
      }}
    });
    setBusy(false);
    if (authError) { setError(authError.message); return; }
    if (data.session) router.push("/pending");
    else setMessage("تم إرسال طلب التسجيل. افتح بريدك الإلكتروني لتأكيد الحساب، ثم سجّل الدخول. سيبقى الحساب بانتظار موافقة الإدارة.");
  }

  return <main className="auth-shell"><section className="auth-card">
    <Link href="/" className="auth-brand">مداد <small>MEDAD</small></Link>
    <span className="auth-kicker">خطوتك الأولى نحو المعرفة</span>
    <h1>إنشاء حساب جديد</h1>
    <p className="auth-muted">اختر نوع حسابك وأدخل معلوماتك. لن يُفعّل الحساب قبل موافقة الإدارة.</p>
    <form onSubmit={submit} className="auth-form">
      <label>الاسم الكامل<input name="full_name" required minLength={3} placeholder="الاسم واللقب" /></label>
      <label>البريد الإلكتروني<input name="email" type="email" required placeholder="name@example.com" /></label>
      <label>رقم الهاتف<input name="phone" type="tel" placeholder="05 أو 06 أو 07..." /></label>
      <label>نوع الحساب<select value={role} onChange={e=>setRole(e.target.value)}><option value="student">تلميذ</option><option value="teacher">أستاذ</option><option value="guardian">ولي أمر</option></select></label>
      {role === "student" && <>
        <label>الطور الدراسي<select value={stage} onChange={e=>{setStage(e.target.value);setGrade("1")}}><option value="primary">ابتدائي</option><option value="middle">متوسط</option><option value="secondary">ثانوي</option></select></label>
        <label>السنة الدراسية<select value={grade} onChange={e=>setGrade(e.target.value)}>{Array.from({length:stage==="primary"?5:stage==="middle"?4:3},(_,i)=><option key={i+1} value={String(i+1)}>{i+1}</option>)}</select></label>
      </>}
      <label>اسم المؤسسة (اختياري)<input name="school_name" placeholder="اسم المدرسة أو الثانوية" /></label>
      <label>كلمة المرور<input name="password" type="password" required minLength={8} placeholder="8 أحرف على الأقل" /></label>
      <button disabled={busy}>{busy ? "جارٍ إنشاء الحساب..." : "إنشاء الحساب"}</button>
    </form>
    {error && <p className="auth-error">{error}</p>}
    {message && <p className="auth-success">{message}</p>}
    <p className="auth-foot">لديك حساب؟ <Link href="/login">سجّل الدخول</Link></p>
  </section></main>;
}
