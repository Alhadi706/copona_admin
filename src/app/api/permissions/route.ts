import { supabase } from '../lib/supabaseClient';
import { NextRequest, NextResponse } from 'next/server';

export async function POST(request: NextRequest) {
  // مثال: تحديث صلاحيات مستخدم
  const { userId, role } = await request.json();
  const { data, error } = await supabase.from('users').update({ role }).eq('id', userId);
  if (error) {
    return NextResponse.json({ error: error.message }, { status: 500 });
  }
  return NextResponse.json({ user: data[0] });
}
