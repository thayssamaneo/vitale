'use client';

import React, { createContext, useCallback, useContext, useEffect, useState } from 'react';
import { onAuthStateChanged, type User } from 'firebase/auth';
import { getFirebaseAuth, isFirebaseConfigured } from '@/models/firebase';
import type { ContatoEmergencia, UsuarioVitale } from '@/models/entities';
import {
  loadUserDocument,
  saveUserEmergencyContacts,
  signInUser,
  signOutUser,
  signUpUser,
  updateUserProfile,
  type DadosAtualizacaoPerfil,
  type DadosCadastroInput,
} from '@/models/userModel';

export type { DadosAtualizacaoPerfil, DadosCadastroInput };

interface AuthContextValue {
  firebaseUser: User | null;
  usuario: UsuarioVitale | null;
  loading: boolean;
  firebaseReady: boolean;
  signIn: (email: string, senha: string) => Promise<void>;
  signUp: (dados: DadosCadastroInput) => Promise<void>;
  signOut: () => Promise<void>;
  refreshProfile: () => Promise<void>;
  updateProfileData: (dados: DadosAtualizacaoPerfil) => Promise<void>;
  saveEmergencyContacts: (contatos: ContatoEmergencia[]) => Promise<void>;
}

const AuthContext = createContext<AuthContextValue | undefined>(undefined);

export function AuthProvider({ children }: { children: React.ReactNode }) {
  const [firebaseUser, setFirebaseUser] = useState<User | null>(null);
  const [usuario, setUsuario] = useState<UsuarioVitale | null>(null);
  const [loading, setLoading] = useState<boolean>(() => Boolean(isFirebaseConfigured));

  useEffect(() => {
    if (!isFirebaseConfigured) {
      return;
    }

    const auth = getFirebaseAuth();
    if (!auth) {
      const timer = setTimeout(() => setLoading(false), 0);
      return () => clearTimeout(timer);
    }

    const unsubscribe = onAuthStateChanged(auth, async (user) => {
      setFirebaseUser(user);
      if (user) {
        const profile = await loadUserDocument(user);
        setUsuario(profile);
      } else {
        setUsuario(null);
      }
      setLoading(false);
    });

    return () => unsubscribe();
  }, []);

  const signIn = useCallback(async (email: string, senha: string) => {
    const { user, profile } = await signInUser(email, senha);
    setFirebaseUser(user);
    setUsuario(profile);
  }, []);

  const signUp = useCallback(async (dados: DadosCadastroInput) => {
    const { user, profile } = await signUpUser(dados);
    setFirebaseUser(user);
    setUsuario(profile);
  }, []);

  const signOut = useCallback(async () => {
    await signOutUser();
    setFirebaseUser(null);
    setUsuario(null);
  }, []);

  const refreshProfile = useCallback(async () => {
    if (!firebaseUser) return;
    const profile = await loadUserDocument(firebaseUser);
    setUsuario(profile);
  }, [firebaseUser]);

  const updateProfileData = useCallback(
    async (dados: DadosAtualizacaoPerfil) => {
      if (!firebaseUser) {
        throw new Error('Sessão inválida. Entre novamente para atualizar seus dados.');
      }
      await updateUserProfile(firebaseUser, usuario, dados);

      const temIdade = typeof dados.idade === 'number' && !Number.isNaN(dados.idade);
      setUsuario((prev) =>
        prev
          ? {
              ...prev,
              nome: dados.nome.trim(),
              idade: temIdade ? dados.idade : undefined,
              cep: dados.cep !== undefined ? dados.cep : prev.cep,
              ultima_atualizacao: new Date().toISOString(),
            }
          : prev
      );
    },
    [firebaseUser, usuario]
  );

  const saveEmergencyContacts = useCallback(
    async (contatos: ContatoEmergencia[]) => {
      if (!firebaseUser) {
        throw new Error('Sessão inválida. Entre novamente para salvar contatos.');
      }
      const listaNormalizada = await saveUserEmergencyContacts(
        firebaseUser,
        usuario,
        contatos
      );
      setUsuario((prev) =>
        prev
          ? {
              ...prev,
              contatos_emergencia: listaNormalizada,
              ultima_atualizacao: new Date().toISOString(),
            }
          : prev
      );
    },
    [firebaseUser, usuario]
  );

  return (
    <AuthContext.Provider
      value={{
        firebaseUser,
        usuario,
        loading,
        firebaseReady: isFirebaseConfigured,
        signIn,
        signUp,
        signOut,
        refreshProfile,
        updateProfileData,
        saveEmergencyContacts,
      }}
    >
      {children}
    </AuthContext.Provider>
  );
}

export function useAuth(): AuthContextValue {
  const ctx = useContext(AuthContext);
  if (!ctx) {
    throw new Error('useAuth deve ser utilizado dentro de um AuthProvider.');
  }
  return ctx;
}
