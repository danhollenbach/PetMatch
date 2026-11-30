import { useEffect, useState } from "react"
import { request } from "@/lib/api"
import { useDb } from "./db"
import type { AnimalDisponivel, PedidoDetalhado, ResumoAbrigo } from "@/types/db"

/**
 * Lê uma rota baseada em view do banco. Recarrega sempre que o snapshot muda
 * (o DbProvider troca o objeto `db` depois de cada gravação confirmada).
 */
function useView<T>(path: string): { data: T | undefined; error: Error | null } {
  const { db } = useDb()
  const [state, setState] = useState<{ path: string; data: T | undefined; error: Error | null }>({ path, data: undefined, error: null })
  useEffect(() => {
    const controller = new AbortController()
    request<T>(path, { signal: controller.signal })
      .then(data => { if (!controller.signal.aborted) setState({ path, data, error: null }) })
      .catch(cause => { if (!controller.signal.aborted) setState(s => ({ path, data: s.path === path ? s.data : undefined, error: cause instanceof Error ? cause : new Error("Falha ao carregar.") })) })
    return () => controller.abort()
  }, [path, db])
  return state.path === path ? state : { data: undefined, error: null }
}

export const useCatalogo = () => useView<AnimalDisponivel[]>("/catalogo")
export const useResumoAbrigos = () => useView<ResumoAbrigo[]>("/resumo-abrigos")
export function useResumoAbrigo(cnpj: string) {
  const { data, error } = useResumoAbrigos()
  return { data: data?.find(r => r.cnpj === cnpj), loading: !data && !error, error }
}
export const usePedidosAbrigo = (cnpj: string) => useView<PedidoDetalhado[]>(`/abrigos/${cnpj}/pedidos`)
