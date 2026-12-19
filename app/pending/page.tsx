import Link from "next/link";

export default function PendingPage() {
  return <main className="auth-shell"><section className="auth-card pending-card">
    <span className="pending-mark">✓</span><span className="auth-kicker">تم استلام طلبك</span>
    <h1>مرحباً بك في مداد</h1>
    <p className="auth-muted">حسابك قيد مراجعة الإدارة. ستتمكن من استخدام المنصة بعد الموافقة على طلبك. إذا لم تؤكد بريدك الإلكتروني بعد، تحقق من صندوق الوارد.</p>
    <Link className="auth-home" href="/">العودة إلى الصفحة الرئيسية</Link>
  </section></main>;
}
