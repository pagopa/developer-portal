'use client';

import FeedbackIcon from '@mui/icons-material/Feedback';
import { Box, Button, Stack } from '@mui/material';
import { useId, useState } from 'react';

interface GuideFeedbackLinkProps {
  readonly label: string;
  readonly href: string;
}

const GuideFeedbackLink = ({ label, href }: GuideFeedbackLinkProps) => {
  const [expanded, setExpanded] = useState(false);
  const panelId = useId();

  return (
    <Stack alignItems='flex-end'>
      <Button
        type='button'
        aria-expanded={expanded}
        aria-controls={panelId}
        onClick={() => setExpanded((isExpanded) => !isExpanded)}
        variant='text'
        startIcon={<FeedbackIcon />}
        sx={{
          width: { xs: '185px', lg: '192px' },
          height: { xs: '32px', lg: '48px' },
          padding: '0 12px',
          flexShrink: 0,
          backgroundColor: 'grey.100',
          color: 'primary.main',
          borderRadius: { xs: '0 0 0 16px', lg: '0 0 0 18px' },
          fontSize: { xs: '14px', lg: '16px' },
          fontWeight: 600,
          whiteSpace: 'nowrap',
          '& .MuiButton-startIcon': {
            marginLeft: 0,
            marginRight: '8px',
            '& > :nth-of-type(1)': {
              fontSize: { xs: '16px', lg: '24px' },
            },
          },
          '&.MuiButton-text:hover': { backgroundColor: 'grey.200' },
          '&.Mui-focusVisible': { outlineOffset: '-2px' },
        }}
      >
        {label}
      </Button>
      <Box id={panelId} hidden={!expanded}>
        {expanded && (
          <Box
            component='iframe'
            title={label}
            src={href}
            sx={{
              display: 'block',
              width: 'min(360px, 100vw)',
              height: 'min(500px, 60dvh)',
              border: 0,
            }}
          />
        )}
      </Box>
    </Stack>
  );
};

export default GuideFeedbackLink;
