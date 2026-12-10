'use client';

import { useEffect, useState, type FormEvent } from 'react';
import { useRouter } from 'next/navigation';
import { useAuth } from '@/controllers/AuthController';
import {
  cadastroSchema,
  formatCEP,
  formatCPF,
  formatTelefone,
} from '@/models/validation';

export type ErrosCadastro = Partial<
  Record<
    | 'nome'
    | 'email'
    | 'idade'
    | 'cpf'
    | 'cep'
    | 'senha'
    | 'contatoNome'
    | 'contatoTelefone'
    | 'contatoParentesco',
    string
  >
>;

export function useCadastroController() {
  const { firebaseUser, loading, firebaseReady, signUp } = useAuth();
  const router = useRouter();

  const [nome, setNome] = useState('');
  const [email, setEmail] = useState('');
  const [idade, setIdade] = useState('');
  const [cpf, setCpf] = useState('');
  const [cep, setCep] = useState('');
  const [senha, setSenha] = useState('');
  const [mostrarSenha, setMostrarSenha] = useState(false);

  const [contatoNome, setContatoNome] = useState('');
  const [contatoTelefone, setContatoTelefone] = useState('');
  const [contatoParentesco, setContatoParentesco] = useState('');

  const [errosCampos, setErrosCampos] = useState<ErrosCadastro>({});
  const [erroGeral, setErroGeral] = useState<string | null>(null);
  const [sucesso, setSucesso] = useState(false);
  const [enviando, setEnviando] = useState(false);

  useEffect(() => {
    if (!loading && firebaseUser && !sucesso && !enviando) {
      router.replace('/sintomas');
    }
  }, [loading, firebaseUser, sucesso, enviando, router]);

  async function handleSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setErroGeral(null);
    setErrosCampos({});

    const validacao = cadastroSchema.safeParse({
      nome,
      email,
      idade,
      cpf,
      cep,
      senha,
      contatoNome,
      contatoTelefone,
      contatoParentesco,
    });

    if (!validacao.success) {
      const f = validacao.error.flatten().fieldErrors;
      setErrosCampos({
        nome: f.nome?.[0],
        email: f.email?.[0],
        idade: f.idade?.[0],
        cpf: f.cpf?.[0],
        cep: f.cep?.[0],
        senha: f.senha?.[0],
        contatoNome: f.contatoNome?.[0],
        contatoTelefone: f.contatoTelefone?.[0],
        contatoParentesco: f.contatoParentesco?.[0],
      });
      setErroGeral('Confira os campos destacados em vermelho antes de concluir.');
      return;
    }

    setEnviando(true);
    try {
      const data = validacao.data;
      await signUp({
        nome: data.nome,
        email: data.email,
        idade: data.idade && data.idade.trim() !== '' ? Number(data.idade) : undefined,
        cpf: data.cpf && data.cpf.trim() !== '' ? data.cpf : undefined,
        cep: data.cep && data.cep.trim() !== '' ? data.cep : undefined,
        senha: data.senha,
        contatoEmergencia: {
          nome: data.contatoNome,
          telefone: data.contatoTelefone,
          parentesco: data.contatoParentesco,
        },
      });
      setSucesso(true);
      setTimeout(() => {
        router.replace('/sintomas');
      }, 1200);
    } catch (error) {
      setErroGeral(
        error instanceof Error
          ? error.message
          : 'Não foi possível criar seu cadastro agora. Tente novamente.'
      );
    } finally {
      setEnviando(false);
    }
  }

  return {
    firebaseReady,
    nome,
    setNome,
    email,
    setEmail,
    idade,
    setIdade,
    cpf,
    setCpf: (v: string) => setCpf(formatCPF(v)),
    cep,
    setCep: (v: string) => setCep(formatCEP(v)),
    senha,
    setSenha,
    mostrarSenha,
    toggleMostrarSenha: () => setMostrarSenha((prev) => !prev),
    contatoNome,
    setContatoNome,
    contatoTelefone,
    setContatoTelefone: (v: string) => setContatoTelefone(formatTelefone(v)),
    contatoParentesco,
    setContatoParentesco,
    errosCampos,
    erroGeral,
    sucesso,
    enviando,
    handleSubmit,
  };
}
