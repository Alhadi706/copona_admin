import { cookies } from 'next/headers';
import { redirect } from 'next/navigation';

export default function withAuth(Component: any) {
  return function AuthWrapper(props: any) {
    const cookieStore = cookies();
    const token = cookieStore.get('sb-access-token');
    if (!token) {
      redirect('/login');
      return null;
    }
    return <Component {...props} />;
  };
}
