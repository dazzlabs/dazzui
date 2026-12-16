import { Document20Regular, Folder20Regular } from '@fluentui/react-icons'
import { FileDropzone, FileTrigger, FileItem } from '@dazzlabs/dazzui'
import { useState } from 'react'
import type { Story } from '../lib/story'
export const portable = false

function Picker({ directory = false, trigger = false, disabled = false }) {
  const [files, setFiles] = useState<File[]>([])
  return (
    <div
      style={{
        width: 320,
        display: 'grid',
        justifyItems: trigger ? 'center' : 'stretch',
        gap: 8,
      }}
    >
      {trigger ? (
        <FileTrigger directory={directory} onSelect={setFiles}>
          {directory ? 'Choose folder' : 'Choose file'}
        </FileTrigger>
      ) : (
        <FileDropzone
          icon={Folder20Regular}
          disabled={disabled}
          multiple
          extensions={['png', 'jpg']}
          detail="PNG or JPG · Multiple files"
          onSelect={setFiles}
        />
      )}
      {files.map((file, i) => (
        <FileItem
          icon={Document20Regular}
          key={i}
          name={file.webkitRelativePath || file.name}
          size={file.size + ' B'}
          onRemove={() => setFiles(files.filter(f => f !== file))}
        />
      ))}
    </div>
  )
}

function Row({ progress }: { progress?: number }) {
  const [visible, setVisible] = useState(true)
  return (
    <div style={{ width: 320 }}>
      {visible && (
        <FileItem
          icon={Document20Regular}
          name="Coastline.png"
          size="2.4 MB"
          progress={progress}
          onRemove={() => setVisible(false)}
        />
      )}
    </div>
  )
}

export default {
  id: 'file-dropzone',
  name: 'FileDropzone',
  summary: 'Choose files from the system panel or drop them here.',
  Preview: () => <Picker />,
  examples: [
    { title: 'Disabled', Demo: () => <Picker disabled /> },
    { title: 'Single file', Demo: () => <Picker trigger /> },
    { title: 'Directory', Demo: () => <Picker trigger directory /> },
    { title: 'In progress', Demo: () => <Row progress={42} /> },
    { title: 'Complete', Demo: () => <Row /> },
  ],
} satisfies Story
