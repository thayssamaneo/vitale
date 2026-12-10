'use client';

import { useEffect, useState, type FormEvent } from 'react';
import { useRouter } from 'next/navigation';
import { useAuth } from '@/controllers/AuthController';
import { loginSchema } from '@/models/validation';

export function useLoginController() {
  const { firebaseUser, loading, firebaseReady, signIn } = useAuth();
  const router = useRouter();

  const [email, setEmail] = useState('');
  const [senha, setSenha] = useState('');
  const [mostrarSenha, setMostrarSenha] = useState(false);
  const [erroGeral, setErroGeral] = useState<string | null>(null);
  const [errosCampos, setErrosCampos] = useState<{ email?: string; senha?: string }>({});
  const [enviando, setEnviando] = useState(false);

  // Redireciona usuários já autenticados para a tela principal de sintomas
  useEffect(() => {
    if (!loading && firebaseUser) {
      router.replace('/sintomas');
    }
  }, [loading, firebaseUser, router]);

  async function handleSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setErroGeral(null);
    setErrosCampos({});

    const resultado = loginSchema.safeParse({ email, senha });
    if (!resultado.success) {
      const fieldErrors = resultado.error.flatten().fieldErrors;
      setErrosCampos({
        email: fieldErrors.email?.[0],
        senha: fieldErrors.senha?.[0],
      });
      return;
    }

    setEnviando(true);
    try {
      await signIn(resultado.data.email, resultado.data.senha);
      router.replace('/sintomas');
    } catch (error) {
      setErroGeral(
        error instanceof Error
          ? error.message
          : 'Não foi possível entrar. Confira seu e-mail e senha.'
      );
    } finally {
      setEnviando(false);
    }
  }

  return {
    firebaseReady,
    email,
    setEmail,
    senha,
    setSenha,
    mostrarSenha,
    toggleMostrarSenha: () => setMostrarSenha((prev) => !prev),
    erroGeral,
    errosCampos,
    enviando,
    handleSubmit,
  };
}
