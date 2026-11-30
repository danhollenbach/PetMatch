import { createContext, useCallback, useContext, useEffect, useState, type ReactNode } from "react"
import { request } from "@/lib/api"
import { useDb } from "./db"

/**
 * Quais animais têm foto em FOTO_ANIMAL (GET /api/fotos: id e versão, sem os bytes).
 * Recarrega a cada novo snapshot e depois de enviar/remover uma foto, para que
 * as miniaturas do catálogo e do painel acompanhem o banco.
 */
type PhotosValue = { versoes: Map<number, number>; recarregar: () => void }
const PhotosContext = createContext<PhotosValue>({ versoes: new Map(), recarregar: () => {} })

export function PhotosProvider({ children }: { children: ReactNode }) {
  const { db } = useDb()
  const [versoes, setVersoes] = useState<Map<number, number>>(new Map())
  const [geracao, setGeracao] = useState(0)
  useEffect(() => {
    const controller = new AbortController()
    request<{ id_animal: number; versao: number }[]>("/fotos", { signal: controller.signal })
      .then((linhas) => { if (!controller.signal.aborted) setVersoes(new Map(linhas.map((l) => [l.id_animal, l.versao]))) })
      // Sem a lista, as telas continuam com a ilustração; a página do animal ainda busca a foto diretamente.
      .catch(() => {})
    return () => controller.abort()
  }, [db, geracao])
  const recarregar = useCallback(() => setGeracao((g) => g + 1), [])
  return <PhotosContext.Provider value={{ versoes, recarregar }}>{children}</PhotosContext.Provider>
}

export const usePhotos = () => useContext(PhotosContext)

/** URL da foto do animal com a versão na query (evita imagem antiga em cache), ou null se não houver foto. */
export function useFotoUrl(idAnimal?: number) {
  const { versoes } = usePhotos()
  const versao = idAnimal === undefined ? undefined : versoes.get(idAnimal)
  return versao === undefined ? null : `/api/animais/${idAnimal}/foto?v=${versao}`
}
