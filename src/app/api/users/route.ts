import { supabase } from '../lib/supabaseClient';
import { firebaseAuth } from '../lib/firebaseAdmin';
import { NextRequest, NextResponse } from 'next/server';

export async function GET() {
  // مثال: جلب جميع المستخدمين من Supabase
  const { data, error } = await supabase.from('users').select('*');
  if (error) {
    return NextResponse.json({ error: error.message }, { status: 500 });
  }
  return NextResponse.json({ users: data });
}

export async function POST(request: NextRequest) {
  // مثال: إضافة مستخدم جديد إلى Supabase
  const body = await request.json();
  const { data, error } = await supabase.from('users').insert([body]);
  if (error) {
    return NextResponse.json({ error: error.message }, { status: 500 });
  }
  return NextResponse.json({ user: data[0] });
}
